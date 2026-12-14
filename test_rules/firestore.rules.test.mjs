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
import { doc, collection, setDoc, updateDoc, deleteDoc, writeBatch, getDoc, getDocs, serverTimestamp } from 'firebase/firestore';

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
    // Test codes only (never real login codes).
    await setDoc(doc(db, 'staffRoster/111111'), { fullName: 'Sam', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1' });
    await setDoc(doc(db, 'staffRoster/222222'), { fullName: 'Ann', role: 'admin', active: true, createdAt: 1, createdBy: 'root' });
    await setDoc(doc(db, 'staffRoster/333333'), { fullName: 'Dan', role: 'staff', active: false, createdAt: 1, createdBy: 'admin1' });
    await setDoc(doc(db, 'staffRoster/444444'), { fullName: 'Tom', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1' });
    await setDoc(doc(db, 'users/staff1'), { fullName: 'Sam', role: 'staff' });
    await setDoc(doc(db, 'users/staff1/private/auth'), { code: '111111' });
    await setDoc(doc(db, 'users/admin1'), { fullName: 'Ann', role: 'admin' });
    await setDoc(doc(db, 'users/admin1/private/auth'), { code: '222222' });
    await setDoc(doc(db, 'users/disabled1'), { fullName: 'Dan', role: 'staff' });
    await setDoc(doc(db, 'users/disabled1/private/auth'), { code: '333333' });
    await setDoc(doc(db, 'units/L-07'), {
      modelId: 'latitude-5440', status: 'available',
      bookings: [entry('other', '2026-12-01', '2026-12-03')],
    });
    await setDoc(doc(db, 'reservations/other'), resDoc({ userId: 'bob' }));
    await setDoc(doc(db, 'reservations/mine'), resDoc({ userId: 'alice' }));
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();

// What the app does at staff sign-in: the profile and its private login code
// are written in ONE batch.
const staffLogin = (uid, role, code, extra = {}) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, `users/${uid}`), { fullName: 'Name', role, ...extra });
  batch.set(doc(db, `users/${uid}/private/auth`), { code });
  return batch.commit();
};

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

// ---------- staff and admin login (staffRoster) ----------
test('a correct active code creates a staff profile', async () => {
  await assertSucceeds(staffLogin('newstaff', 'staff', '111111'));
});

test('a correct admin code creates an admin profile', async () => {
  await assertSucceeds(staffLogin('newadmin', 'admin', '222222'));
});

test('a wrong code is refused', async () => {
  await assertFails(staffLogin('x1', 'staff', '999999'));
});

test('a disabled code is refused', async () => {
  await assertFails(staffLogin('x2', 'staff', '333333'));
});

test('a staff code cannot be used to become admin', async () => {
  await assertFails(staffLogin('x3', 'admin', '111111'));
});

test('a student profile cannot carry a private login code', async () => {
  await assertFails(staffLogin('x4', 'student', '111111'));
});

test('a profile without its private code cannot be staff', async () => {
  await assertFails(setDoc(doc(as('x5'), 'users/x5'), { fullName: 'X', role: 'staff' }));
});

test('staff login works after the language-only profile exists', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/lang1'), { language: 'he' });
  });
  await assertSucceeds(staffLogin('lang1', 'staff', '111111', { language: 'he' }));
});

test('staff cannot make themselves admin or change their code', async () => {
  await assertFails(updateDoc(doc(as('staff1'), 'users/staff1'), { role: 'admin' }));
  await assertFails(updateDoc(doc(as('staff1'), 'users/staff1/private/auth'), { code: '222222' }));
  await assertFails(setDoc(doc(as('staff1'), 'users/staff1/private/auth'), { code: '222222' }));
  await assertFails(deleteDoc(doc(as('staff1'), 'users/staff1/private/auth')));
  await assertSucceeds(updateDoc(doc(as('staff1'), 'users/staff1'), { language: 'ar' }));
});

// ---------- the login code is private ----------
test('a staff member cannot read the admin\'s login code or profile', async () => {
  await assertFails(getDoc(doc(as('staff1'), 'users/admin1/private/auth')));
  await assertFails(getDoc(doc(as('staff1'), 'users/admin1')));
});

test('a student cannot read anybody\'s login code or profile', async () => {
  await assertFails(getDoc(doc(as('alice'), 'users/admin1/private/auth')));
  await assertFails(getDoc(doc(as('alice'), 'users/staff1')));
});

test('even an admin cannot read another admin\'s or a staff member\'s code', async () => {
  await assertFails(getDoc(doc(as('admin1'), 'users/staff1/private/auth')));
  await assertFails(getDoc(doc(as('admin1'), 'users/staff1')));
});

test('the owner reads their own profile and login code', async () => {
  await assertSucceeds(getDoc(doc(as('admin1'), 'users/admin1')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'users/admin1/private/auth')));
});

test('nobody can write a private code document for another user', async () => {
  await assertFails(setDoc(doc(as('staff1'), 'users/alice/private/auth'), { code: '111111' }));
  await assertFails(setDoc(doc(as('alice'), 'users/alice/private/auth'), { code: '111111' }));
});

test('listing users or private documents is refused', async () => {
  await assertFails(getDocs(collection(as('staff1'), 'users')));
  await assertFails(getDocs(collection(as('staff1'), 'users/admin1/private')));
});

test('a student cannot turn into staff after the profile is finished', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'users/alice'), { role: 'staff' }));
});

test('staff and students cannot read the roster', async () => {
  await assertFails(getDoc(doc(as('staff1'), 'staffRoster/111111')));
  await assertFails(getDoc(doc(as('alice'), 'staffRoster/111111')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'staffRoster/111111')));
});

test('staff cannot write the roster', async () => {
  await assertFails(setDoc(doc(as('staff1'), 'staffRoster/555555'),
    { fullName: 'Evil', role: 'admin', active: true, createdAt: 1, createdBy: 'staff1' }));
  await assertFails(updateDoc(doc(as('staff1'), 'staffRoster/444444'), { active: false }));
});

test('an admin adds a staff member', async () => {
  await assertSucceeds(setDoc(doc(as('admin1'), 'staffRoster/555555'),
    { fullName: 'Rita', role: 'staff', active: true, createdAt: serverTimestamp(), createdBy: 'admin1' }));
});

test('an admin cannot add a roster entry with a bad code or extra fields', async () => {
  const db = as('admin1');
  await assertFails(setDoc(doc(db, 'staffRoster/12345'),
    { fullName: 'Rita', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1' }));
  await assertFails(setDoc(doc(db, 'staffRoster/555556'),
    { fullName: 'Rita', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1', extra: 1 }));
});

test('an admin disables and enables another member', async () => {
  const db = as('admin1');
  await assertSucceeds(updateDoc(doc(db, 'staffRoster/444444'), { active: false }));
  await assertSucceeds(updateDoc(doc(db, 'staffRoster/444444'), { active: true }));
});

test('an admin cannot disable themselves, or change other roster fields', async () => {
  const db = as('admin1');
  await assertFails(updateDoc(doc(db, 'staffRoster/222222'), { active: false }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { role: 'admin' }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { fullName: 'Other' }));
});

test('nobody deletes roster entries', async () => {
  await assertFails(deleteDoc(doc(as('admin1'), 'staffRoster/444444')));
});

test('a disabled staff member loses handover and read permissions at once', async () => {
  // active staff can hand over
  await assertSucceeds(updateDoc(doc(as('staff1'), 'reservations/mine'), { status: 'active' }));
  // staff1's roster entry is disabled by the admin
  await assertSucceeds(updateDoc(doc(as('admin1'), 'staffRoster/111111'), { active: false }));
  await assertFails(updateDoc(doc(as('staff1'), 'reservations/mine'), { status: 'returned' }));
  await assertFails(getDoc(doc(as('staff1'), 'reservations/mine')));
  await assertFails(updateDoc(doc(as('staff1'), 'units/L-07'), { status: 'loaned' }));
});

test('a staff member whose roster entry was disabled cannot hand over', async () => {
  await assertFails(updateDoc(doc(as('disabled1'), 'reservations/mine'), { status: 'active' }));
  await assertFails(getDoc(doc(as('disabled1'), 'reservations/mine')));
});

test('an admin has the staff permissions', async () => {
  await assertSucceeds(updateDoc(doc(as('admin1'), 'reservations/mine'), { status: 'active' }));
});
