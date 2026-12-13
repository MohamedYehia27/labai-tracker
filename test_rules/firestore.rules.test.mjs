// Firestore security rules tests (Firebase Emulator).
//   npm run test:rules
// Runs `firebase emulators:exec --only firestore "node --test test_rules"`.
import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc, writeBatch, getDoc, serverTimestamp } from 'firebase/firestore';

let env;
const entry = (id, start = '2026-12-20', end = '2026-12-26') =>
  ({ reservationId: id, start, end, pickedUp: false });
const resDoc = (over = {}) => ({
  unitId: 'L-07', modelId: 'latitude-5440', userId: 'alice', userName: 'Alice',
  startDate: '2026-12-20', endDate: '2026-12-26', days: 7, status: 'reserved',
  payment: { depositPaid: false, schedule: [{ number: 1, amount: 105, paid: false }] },
  ...over,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'labai-rules-test',
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/alice'), { fullName: 'Alice', role: 'student' });
    await setDoc(doc(db, 'users/bob'), { fullName: 'Bob', role: 'student' });
    await setDoc(doc(db, 'users/staff1'), { fullName: 'Sam', role: 'staff' });
    await setDoc(doc(db, 'units/L-07'), {
      modelId: 'latitude-5440', status: 'available',
      bookings: [entry('other', '2026-12-01', '2026-12-03')],
    });
    await setDoc(doc(db, 'reservations/other'), resDoc({ userId: 'bob' }));
    await setDoc(doc(db, 'reservations/mine'), resDoc({ userId: 'alice' }));
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();

// ---------- users and roles ----------
test('a new profile can only be a student', async () => {
  await assertSucceeds(setDoc(doc(as('carol'), 'users/carol'), { fullName: 'C', role: 'student' }));
  await assertFails(setDoc(doc(as('dave'), 'users/dave'), { fullName: 'D', role: 'staff' }));
});

test('a user cannot change their own role', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'users/alice'), { role: 'staff' }));
  await assertSucceeds(updateDoc(doc(as('alice'), 'users/alice'), { language: 'ar' }));
});

// ---------- reservations ----------
test('reservations are private to the student and staff', async () => {
  await assertSucceeds(getDoc(doc(as('alice'), 'reservations/mine')));
  await assertFails(getDoc(doc(as('bob'), 'reservations/mine')));
  await assertSucceeds(getDoc(doc(as('staff1'), 'reservations/mine')));
});

test('a student cannot mark a reservation active or returned', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'reservations/mine'), { status: 'active' }));
  await assertFails(updateDoc(doc(as('alice'), 'reservations/mine'), { status: 'returned' }));
  await assertSucceeds(updateDoc(doc(as('staff1'), 'reservations/mine'), { status: 'active' }));
});

test('a student cannot record a payment', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'reservations/mine'), {
    'payment.depositPaid': true,
  }));
});

// ---------- units.bookings: adding ----------
test('adding an entry with the matching new reservation succeeds', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/new1'), resDoc());
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('new1')],
    updatedAt: serverTimestamp(),
  });
  await assertSucceeds(batch.commit());
});

test('adding an entry without creating the reservation is refused', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('ghost')],
  }));
});

test('adding an entry for somebody else\'s reservation is refused', async () => {
  // "other" already exists and belongs to bob
  await assertFails(updateDoc(doc(as('alice'), 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('other', '2026-12-10', '2026-12-12')],
  }));
});

test('the entry dates must match the reservation', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/new2'), resDoc());
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('new2', '2026-12-20', '2026-12-30')],
  });
  await assertFails(batch.commit());
});

test('the entry unit must match the reservation unit', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/new3'), resDoc({ unitId: 'L-99' }));
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('new3')],
  });
  await assertFails(batch.commit());
});

test('a reservation of another user cannot be used to add an entry', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/new4'), resDoc({ userId: 'bob' }));
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('new4')],
  });
  await assertFails(batch.commit());
});

test('adding two entries at once is refused', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/n5'), resDoc());
  batch.set(doc(db, 'reservations/n6'), resDoc());
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('n5'), entry('n6')],
  });
  await assertFails(batch.commit());
});

// ---------- units.bookings: removing ----------
test('removing the entry of my own booking that I cancel succeeds', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'units/L-07'), {
      modelId: 'latitude-5440', status: 'available',
      bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('mine')],
    });
  });
  const db = as('alice');
  const batch = writeBatch(db);
  batch.update(doc(db, 'reservations/mine'), { status: 'cancelled', statusChangedAt: serverTimestamp() });
  batch.update(doc(db, 'units/L-07'), { bookings: [entry('other', '2026-12-01', '2026-12-03')] });
  await assertSucceeds(batch.commit());
});

test('removing an entry without closing my reservation is refused', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'units/L-07'), {
      modelId: 'latitude-5440', status: 'available',
      bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('mine')],
    });
  });
  await assertFails(updateDoc(doc(as('alice'), 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03')],
  }));
});

test('a student cannot remove somebody else\'s entry', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.update(doc(db, 'reservations/mine'), { status: 'cancelled', statusChangedAt: serverTimestamp() });
  batch.update(doc(db, 'units/L-07'), { bookings: [] }); // removes bob's "other" entry
  await assertFails(batch.commit());
});

test('staff may change bookings and unit status', async () => {
  const db = as('staff1');
  await assertSucceeds(updateDoc(doc(db, 'units/L-07'), { status: 'loaned', bookings: [] }));
});

// ---------- units: other fields ----------
test('a student cannot change the unit status or other fields', async () => {
  const db = as('alice');
  await assertFails(updateDoc(doc(db, 'units/L-07'), { status: 'loaned' }));
  await assertFails(updateDoc(doc(db, 'units/L-07'), { modelId: 'x' }));
  await assertFails(updateDoc(doc(db, 'units/L-07'), { bookings: [] }));
});

test('nobody creates or deletes units or catalog documents from the app', async () => {
  await assertFails(setDoc(doc(as('staff1'), 'units/NEW-1'), { modelId: 'x' }));
  await assertFails(setDoc(doc(as('alice'), 'models/x'), { name: 'x' }));
});
