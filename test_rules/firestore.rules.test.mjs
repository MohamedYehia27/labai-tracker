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
import { increment, doc, collection, setDoc, updateDoc, deleteDoc, writeBatch, getDoc, getDocs, serverTimestamp, Timestamp } from 'firebase/firestore';

let env;
const entry = (id, start = '2026-12-20', end = '2026-12-26') =>
  ({ reservationId: id, start, end, pickedUp: false });
// The model costs 15 per day and is worth 5000: 7 days = 105, deposit 1000.
const payOf = (over = {}) => ({
  method: 'cash', totalAmount: 105, depositAmount: 1000, installments: 1,
  schedule: [{ number: 1, amount: 105, paid: false, paidAt: null }],
  depositPaid: false, depositRefund: null, payments: [], ...over,
});
const resDoc = (over = {}) => ({
  unitId: 'L-07', modelId: 'latitude-5440', userId: 'alice', userName: 'Alice',
  startDate: '2026-12-20', endDate: '2026-12-26', days: 7, status: 'reserved',
  dailyPrice: 15, deviceValue: 5000, payment: payOf(),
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
    await setDoc(doc(db, 'models/latitude-5440'), { name: 'Latitude', dailyPrice: 15, deviceValue: 5000 });
    await setDoc(doc(db, 'units/L-08'), { modelId: 'latitude-5440', status: 'available', bookings: [] });
    await setDoc(doc(db, 'units/L-09'), { modelId: 'latitude-5440', status: 'available', bookings: [] });
    await setDoc(doc(db, 'units/L-10'), { modelId: 'latitude-5440', status: 'available', bookings: [] });
    await setDoc(doc(db, 'models/cheap'), { name: 'Cheap', dailyPrice: 1, deviceValue: 100 });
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

// ---------- shifts (staff hours) ----------
const ago = (ms) => Timestamp.fromMillis(Date.now() - ms);
const shiftData = (uid, name, code, over = {}) => ({
  uid, fullName: name, code, startAt: serverTimestamp(), endAt: null,
  editedBy: null, editedByName: null, editedAt: null, ...over,
});
// What the app does to start a shift: the shift and its "open" marker, one batch.
const openShift = (uid, name, code, id = 's1', over = {}) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, `shifts/${id}`), shiftData(uid, name, code, over));
  batch.set(doc(db, `openShifts/${uid}`), { shiftId: id });
  return batch.commit();
};
// What the app does to end it: endAt and the marker removal, one batch.
const closeShift = (uid, id = 's1', endAt = serverTimestamp()) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, `shifts/${id}`), { endAt });
  batch.delete(doc(db, `openShifts/${uid}`));
  return batch.commit();
};
// An open shift that already exists (set up without the rules).
const seedOpenShift = (uid, name, code, id = 's1', startAt = ago(3 * 3600e3)) =>
  env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `shifts/${id}`), shiftData(uid, name, code, { startAt }));
    await setDoc(doc(db, `openShifts/${uid}`), { shiftId: id });
  });
const seedClosedShift = (uid, name, code, id = 'c1') =>
  env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `shifts/${id}`),
      shiftData(uid, name, code, { startAt: ago(10 * 3600e3), endAt: ago(6 * 3600e3) }));
  });
const adminEdit = (changes, id = 's1', extra = {}) => {
  const db = as('admin1');
  const batch = writeBatch(db);
  batch.update(doc(db, `shifts/${id}`), {
    editedBy: 'admin1', editedByName: 'Ann', editedAt: serverTimestamp(), ...changes,
  });
  if (extra.dropMarker) batch.delete(doc(db, `openShifts/${extra.dropMarker}`));
  return batch.commit();
};

test('active staff open their own shift at the server time', async () => {
  await assertSucceeds(openShift('staff1', 'Sam', '111111'));
});

test('an admin cannot open a shift for themselves', async () => {
  await assertFails(openShift('admin1', 'Ann', '222222'));
  // not even the marker alone
  await assertFails(setDoc(doc(as('admin1'), 'openShifts/admin1'), { shiftId: 's1' }));
});

test('the admin still reads and corrects shifts of staff', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertSucceeds(getDoc(doc(as('admin1'), 'shifts/s1')));
  await assertSucceeds(adminEdit({ endAt: ago(3600e3) }, 's1', { dropMarker: 'staff1' }));
});

test('a shift start time from the phone clock is refused', async () => {
  await assertFails(openShift('staff1', 'Sam', '111111', 's1', { startAt: ago(3600e3) }));
  await assertFails(openShift('staff1', 'Sam', '111111', 's1', { startAt: Timestamp.fromMillis(Date.now() + 3600e3) }));
});

test('nobody opens a shift for somebody else, or under another name or code', async () => {
  const db = as('staff1');
  const batch = writeBatch(db);
  batch.set(doc(db, 'shifts/s1'), shiftData('admin1', 'Ann', '222222'));
  batch.set(doc(db, 'openShifts/admin1'), { shiftId: 's1' });
  await assertFails(batch.commit());
  await assertFails(openShift('staff1', 'Someone else', '111111'));
  await assertFails(openShift('staff1', 'Sam', '444444'));
});

test('students and disabled staff cannot open a shift', async () => {
  await assertFails(openShift('alice', 'Alice', '111111'));
  await assertFails(openShift('disabled1', 'Dan', '333333'));
});

test('a second shift cannot be opened while one is open', async () => {
  await assertSucceeds(openShift('staff1', 'Sam', '111111', 's1'));
  await assertFails(openShift('staff1', 'Sam', '111111', 's2'));
});

test('a shift without its open marker is refused', async () => {
  await assertFails(setDoc(doc(as('staff1'), 'shifts/s1'), shiftData('staff1', 'Sam', '111111')));
});

test('a new shift can start after the previous one was ended', async () => {
  await assertSucceeds(openShift('staff1', 'Sam', '111111', 's1'));
  await assertSucceeds(closeShift('staff1', 's1'));
  await assertSucceeds(openShift('staff1', 'Sam', '111111', 's2'));
});

test('staff end their shift once, at the server time', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertFails(closeShift('staff1', 's1', ago(1000)));
  await assertSucceeds(closeShift('staff1', 's1'));
  // already closed: a second end is refused
  const db = as('staff1');
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { endAt: serverTimestamp() }));
});

test('ending a shift must also remove the open marker, and not the other way', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertFails(updateDoc(doc(as('staff1'), 'shifts/s1'), { endAt: serverTimestamp() }));
  await assertFails(deleteDoc(doc(as('staff1'), 'openShifts/staff1')));
});

test('staff cannot change times, name or owner of a shift, or delete it', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  const db = as('staff1');
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { startAt: ago(10 * 3600e3) }));
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { fullName: 'X' }));
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { editedBy: 'staff1' }));
  await assertFails(deleteDoc(doc(db, 'shifts/s1')));
  await seedClosedShift('staff1', 'Sam', '111111');
  await assertFails(updateDoc(doc(db, 'shifts/c1'), { endAt: ago(1000) }));
  await assertFails(deleteDoc(doc(db, 'shifts/c1')));
});

test('another staff member cannot end somebody else\'s shift', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  const db = as('admin1');
  const batch = writeBatch(db);
  // not the admin path either: no edit stamps
  batch.update(doc(db, 'shifts/s1'), { endAt: serverTimestamp() });
  batch.delete(doc(db, 'openShifts/staff1'));
  await assertFails(batch.commit());
});

test('staff read their own shifts only; the admin reads all', async () => {
  await seedClosedShift('staff1', 'Sam', '111111', 'c1');
  await seedClosedShift('admin1', 'Ann', '222222', 'c2');
  await assertSucceeds(getDoc(doc(as('staff1'), 'shifts/c1')));
  await assertFails(getDoc(doc(as('staff1'), 'shifts/c2')));
  await assertFails(getDoc(doc(as('alice'), 'shifts/c1')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'shifts/c1')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'shifts/c2')));
});

test('a query for all shifts is refused to staff, a query for their own is fine', async () => {
  const { query, where } = await import('firebase/firestore');
  await seedClosedShift('staff1', 'Sam', '111111', 'c1');
  await assertFails(getDocs(collection(as('staff1'), 'shifts')));
  await assertSucceeds(getDocs(query(collection(as('staff1'), 'shifts'), where('uid', '==', 'staff1'))));
  await assertSucceeds(getDocs(collection(as('admin1'), 'shifts')));
});

test('staff cannot read the hourly wage (the roster is admin only)', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'staffRoster/555555'), { fullName: 'Wage', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1', hourlyWage: 40 });
  });
  await assertFails(getDoc(doc(as('staff1'), 'staffRoster/555555')));
  await assertFails(getDocs(collection(as('staff1'), 'staffRoster')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'staffRoster/555555')));
});

test('only an admin sets the hourly wage, a number from 0 to 1000', async () => {
  await assertFails(updateDoc(doc(as('staff1'), 'staffRoster/111111'), { hourlyWage: 50 }));
  await assertFails(updateDoc(doc(as('alice'), 'staffRoster/111111'), { hourlyWage: 50 }));
  const db = as('admin1');
  await assertSucceeds(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: 42.5 }));
  await assertSucceeds(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: 0 }));
  await assertFails(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: -1 }));
  await assertFails(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: 5000 }));
  await assertFails(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: '40' }));
  // the wage cannot be changed together with other fields
  await assertFails(updateDoc(doc(db, 'staffRoster/111111'), { hourlyWage: 40, role: 'admin' }));
});

test('a new roster entry may carry a wage and a member id', async () => {
  const db = as('admin1');
  const base = { fullName: 'New Person', role: 'staff', active: true, createdAt: serverTimestamp(), createdBy: 'admin1' };
  await assertSucceeds(setDoc(doc(db, 'staffRoster/666666'), { ...base, hourlyWage: 38, memberId: '666666' }));
  await assertFails(setDoc(doc(db, 'staffRoster/777777'), { ...base, hourlyWage: -5 }));
  await assertFails(setDoc(doc(db, 'staffRoster/888888'), { ...base, bonus: 1 }));
});

test('an admin closes a forgotten shift; the correction records who and when', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertSucceeds(adminEdit({ endAt: ago(3600e3) }, 's1', { dropMarker: 'staff1' }));
  const snap = await getDoc(doc(as('admin1'), 'shifts/s1'));
  if (snap.data().editedBy !== 'admin1' || !snap.data().editedAt) throw new Error('correction not recorded');
  // the employee can start a new shift afterwards
  await assertSucceeds(openShift('staff1', 'Sam', '111111', 's2'));
});

test('an admin correction must be stamped with the admin and the server time', async () => {
  await seedClosedShift('staff1', 'Sam', '111111');
  const db = as('admin1');
  await assertFails(updateDoc(doc(db, 'shifts/c1'), { endAt: ago(5 * 3600e3) }));
  await assertFails(updateDoc(doc(db, 'shifts/c1'), { endAt: ago(5 * 3600e3), editedBy: 'admin1', editedByName: 'Ann', editedAt: ago(1000) }));
  await assertFails(updateDoc(doc(db, 'shifts/c1'), { endAt: ago(5 * 3600e3), editedBy: 'someone', editedByName: 'Ann', editedAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(db, 'shifts/c1'), { endAt: ago(5 * 3600e3), editedBy: 'admin1', editedByName: 'Fake', editedAt: serverTimestamp() }));
  await assertSucceeds(adminEdit({ endAt: ago(5 * 3600e3) }, 'c1'));
  await assertSucceeds(adminEdit({ startAt: ago(11 * 3600e3) }, 'c1'));
});

test('an admin cannot close an open shift without removing its marker, or reopen a closed one', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertFails(adminEdit({ endAt: ago(3600e3) }));
  await seedClosedShift('staff1', 'Sam', '111111');
  await assertFails(adminEdit({ endAt: null }, 'c1'));
});

test('an admin cannot set an end before the start or a time in the future', async () => {
  await seedClosedShift('staff1', 'Sam', '111111');
  await assertFails(adminEdit({ endAt: ago(20 * 3600e3) }, 'c1'));
  await assertFails(adminEdit({ endAt: Timestamp.fromMillis(Date.now() + 3600e3) }, 'c1'));
  await assertFails(adminEdit({ uid: 'admin1', endAt: ago(5 * 3600e3) }, 'c1'));
});

test('nobody, not even an admin, deletes shifts', async () => {
  await seedClosedShift('staff1', 'Sam', '111111');
  await assertFails(deleteDoc(doc(as('admin1'), 'shifts/c1')));
});

// ---------- breaks inside a shift ----------
const pause = (uid, n = 0, start = serverTimestamp(), id = 's1') =>
  updateDoc(doc(as(uid), `shifts/${id}`), {
    onBreak: true, [`breaks.${n}`]: { start, end: null },
  });
const resume = (uid, n = 0, end = serverTimestamp(), id = 's1') =>
  updateDoc(doc(as(uid), `shifts/${id}`), { onBreak: false, [`breaks.${n}.end`]: end });
const endOnBreak = (uid, n = 0, extra = {}) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'shifts/s1'), {
    endAt: serverTimestamp(), onBreak: false, [`breaks.${n}.end`]: serverTimestamp(), ...extra,
  });
  batch.delete(doc(db, `openShifts/${uid}`));
  return batch.commit();
};
const startSam = () => openShift('staff1', 'Sam', '111111', 's1', { onBreak: false, breaks: {} });

test('staff take a break and resume, several times, then end the shift', async () => {
  await assertSucceeds(startSam());
  await assertSucceeds(pause('staff1', 0));
  await assertSucceeds(resume('staff1', 0));
  await assertSucceeds(pause('staff1', 1));
  await assertSucceeds(resume('staff1', 1));
  await assertSucceeds(closeShift('staff1'));
});

test('a shift opened without break fields can still take a break', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertSucceeds(pause('staff1'));
  await assertSucceeds(resume('staff1'));
});

test('a new shift cannot start with breaks already in it', async () => {
  await assertFails(openShift('staff1', 'Sam', '111111', 's1', { onBreak: true }));
  await assertFails(openShift('staff1', 'Sam', '111111', 's1',
    { breaks: { 0: { start: ago(3600e3), end: ago(0) } } }));
});

test('break times from the phone clock are refused', async () => {
  await startSam();
  await assertFails(pause('staff1', 0, ago(3600e3)));
  await assertSucceeds(pause('staff1'));
  await assertFails(resume('staff1', 0, ago(1000)));
  await assertFails(resume('staff1', 0, Timestamp.fromMillis(Date.now() + 3600e3)));
});

test('breaks must alternate and keep their order', async () => {
  await startSam();
  await assertFails(resume('staff1'));
  await assertFails(pause('staff1', 3));
  await assertSucceeds(pause('staff1'));
  await assertFails(pause('staff1', 1));
  await assertSucceeds(resume('staff1'));
  await assertFails(resume('staff1'));
  await assertFails(pause('staff1', 0));
});

test('staff cannot rewrite or remove an earlier break', async () => {
  await startSam();
  await pause('staff1');
  await resume('staff1');
  const db = as('staff1');
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { 'breaks.0.start': serverTimestamp() }));
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { 'breaks.0.end': serverTimestamp() }));
  await assertFails(updateDoc(doc(db, 'shifts/s1'), { breaks: {} }));
  await assertSucceeds(pause('staff1', 1));
  // resuming must not move the start of the running break
  await assertFails(updateDoc(doc(db, 'shifts/s1'),
    { onBreak: false, 'breaks.1.start': ago(60e3), 'breaks.1.end': serverTimestamp() }));
});

test('only the owner takes a break, and only in an open shift', async () => {
  await startSam();
  await assertFails(pause('admin1'));
  await assertFails(pause('alice'));
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/staff2'), { fullName: 'Tom', role: 'staff' });
    await setDoc(doc(ctx.firestore(), 'users/staff2/private/auth'), { code: '444444' });
  });
  await assertFails(pause('staff2'));
  await seedClosedShift('staff1', 'Sam', '111111');
  await assertFails(pause('staff1', 0, serverTimestamp(), 'c1'));
});

test('ending a shift on break closes the break at the same time', async () => {
  await startSam();
  await pause('staff1');
  await assertFails(closeShift('staff1'));
  await assertSucceeds(endOnBreak('staff1'));
  const snap = await getDoc(doc(as('staff1'), 'shifts/s1'));
  const d = snap.data();
  if (!d.breaks['0'].end.isEqual(d.endAt)) throw new Error('break end differs from shift end');
});

test('ending a shift cannot add a break afterwards', async () => {
  await startSam();
  const db = as('staff1');
  const batch = writeBatch(db);
  batch.update(doc(db, 'shifts/s1'), {
    endAt: serverTimestamp(), onBreak: true, 'breaks.0': { start: serverTimestamp(), end: null },
  });
  batch.delete(doc(db, 'openShifts/staff1'));
  await assertFails(batch.commit());
});

test('a disabled staff member cannot take a break', async () => {
  await startSam();
  await updateDoc(doc(as('admin1'), 'staffRoster/111111'), { active: false });
  await assertFails(pause('staff1'));
});

test('an admin closes a shift that was left on a break; breaks stay', async () => {
  await startSam();
  await pause('staff1');
  await assertFails(adminEdit({ breaks: {} }));
  await assertSucceeds(adminEdit({ endAt: Timestamp.now() }, 's1', { dropMarker: 'staff1' }));
});

// ---------- damage reports ----------
test('a damage report is only for the student\'s own booking', async () => {
  const report = (uid, reservationId) => ({
    userId: uid, reservationId, unitId: 'L-07', componentName: 'Charger',
    description: 'Charger is missing', kind: 'pre_existing', reportedAt: serverTimestamp(),
  });
  await assertSucceeds(setDoc(doc(as('alice'), 'damageReports/r1'), report('alice', 'mine')));
  await assertFails(setDoc(doc(as('alice'), 'damageReports/r2'), report('alice', 'other')));
  await assertFails(setDoc(doc(as('bob'), 'damageReports/r3'), report('alice', 'mine')));
});

// ---------- booking price ----------
// What the app does to book: the reservation and the unit entry, one batch.
const book = (id, over, start = '2026-12-20', end = '2026-12-26') => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, `reservations/${id}`), resDoc({ startDate: start, endDate: end, ...over }));
  batch.update(doc(db, 'units/L-07'), {
    bookings: [entry('other', '2026-12-01', '2026-12-03'), entry(id, start, end)],
    updatedAt: serverTimestamp(),
  });
  return batch.commit();
};
const visa = (total, amounts) => payOf({
  method: 'visa', totalAmount: total, installments: amounts.length,
  schedule: amounts.map((a, i) => ({ number: i + 1, amount: a, paid: false, paidAt: null })),
});

test('a booking with the computed price is accepted (cash)', async () => {
  await assertSucceeds(book('p1', {}));
});

test('a price lower than the model price is refused', async () => {
  await assertFails(book('p2', { dailyPrice: 1, payment: payOf({ totalAmount: 7, schedule: [{ number: 1, amount: 7, paid: false, paidAt: null }] }) }));
  // consistent but not the model's price
  await assertFails(book('p3', { dailyPrice: 1, deviceValue: 100, payment: payOf({ totalAmount: 7, depositAmount: 20, schedule: [{ number: 1, amount: 7, paid: false, paidAt: null }] }) }));
  // the real price in the fields but a cheaper total
  await assertFails(book('p4', { payment: payOf({ totalAmount: 7, schedule: [{ number: 1, amount: 7, paid: false, paidAt: null }] }) }));
});

test('the deposit must be 20% of the device value', async () => {
  await assertFails(book('p5', { payment: payOf({ depositAmount: 0 }) }));
  await assertFails(book('p6', { payment: payOf({ depositAmount: 999 }) }));
  await assertFails(book('p7', { deviceValue: 100 }));
});

test('the days must match the dates, also across a year end', async () => {
  await assertFails(book('p8', { days: 1, payment: payOf({ totalAmount: 15, schedule: [{ number: 1, amount: 15, paid: false, paidAt: null }] }) }));
  await assertFails(book('p9', { days: 8 }));
  await assertFails(book('p10', { days: 0 }));
  // 2026-12-30 to 2027-01-02 is 4 days = 60
  const four = payOf({ totalAmount: 60, schedule: [{ number: 1, amount: 60, paid: false, paidAt: null }] });
  await assertSucceeds(book('p11', { days: 4, payment: four }, '2026-12-30', '2027-01-02'));
  await assertFails(book('p12', { days: 3, payment: payOf({ totalAmount: 45, schedule: [{ number: 1, amount: 45, paid: false, paidAt: null }] }) }, '2026-12-30', '2027-01-02'));
});

test('a Visa booking: installments split the rent, one per 30 days at most', async () => {
  // 62 days = 930, 3 installments of 310 (2026-12-20 to 2027-02-19)
  const a = { days: 62 };
  await assertSucceeds(book('v1', { ...a, payment: visa(930, [310, 310, 310]) }, '2026-12-20', '2027-02-19'));
  await assertFails(book('v2', { ...a, payment: visa(930, [310, 310, 310, 0]) }, '2026-12-20', '2027-02-19'));
  await assertFails(book('v3', { ...a, payment: visa(930, [100, 100, 100, 100, 100, 100, 100, 100, 100, 30]) }, '2026-12-20', '2027-02-19'));
  await assertFails(book('v4', { ...a, payment: visa(930, [1, 1, 928]) }, '2026-12-20', '2027-02-19'));
  await assertFails(book('v5', { ...a, payment: visa(930, [930, 0, 0]) }, '2026-12-20', '2027-02-19'));
});

test('the remainder of an uneven split goes to the last installment', async () => {
  // 61 days = 915 in 3: 305 each; 62 days in 4 is too many (only 3 months)
  await assertSucceeds(book('v6', { days: 61, payment: visa(915, [305, 305, 305]) }, '2026-12-20', '2027-02-18'));
});

test('31 days in 2 installments: 232 then 233', async () => {
  await assertSucceeds(book('v7', { days: 31, payment: visa(465, [232, 233]) }, '2026-12-20', '2027-01-19'));
});

test('31 days in 2 installments: the remainder on the first is refused', async () => {
  await assertFails(book('v8', { days: 31, payment: visa(465, [233, 232]) }, '2026-12-20', '2027-01-19'));
});

test('cash has exactly one installment, and nothing is marked paid', async () => {
  await assertFails(book('c1', { payment: payOf({ method: 'cash', installments: 2, schedule: [{ number: 1, amount: 50, paid: false, paidAt: null }, { number: 2, amount: 55, paid: false, paidAt: null }] }) }));
  await assertFails(book('c2', { payment: payOf({ schedule: [{ number: 1, amount: 105, paid: true, paidAt: null }] }) }));
  await assertFails(book('c3', { payment: payOf({ depositPaid: true }) }));
  await assertFails(book('c4', { payment: payOf({ payments: [{ kind: 'deposit', amount: 1000 }] }) }));
  await assertFails(book('c5', { payment: payOf({ depositRefund: 1000 }) }));
  await assertFails(book('c6', { payment: payOf({ method: 'bitcoin' }) }));
  await assertFails(book('c7', { payment: payOf({ extra: 1 }) }));
});

test('the reservation model must be the unit\'s model', async () => {
  await assertFails(book('m1', { modelId: 'cheap', dailyPrice: 1, deviceValue: 100,
    payment: payOf({ totalAmount: 7, depositAmount: 20, schedule: [{ number: 1, amount: 7, paid: false, paidAt: null }] }) }));
});

test('a model without a price cannot be booked', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'models/latitude-5440'), { name: 'Latitude' });
  });
  await assertFails(book('n1', {}));
});

test('staff can still change payments after the booking', async () => {
  await assertSucceeds(updateDoc(doc(as('staff1'), 'reservations/mine'), { 'payment.depositPaid': true }));
});

// ---------- removing staff ----------
const removal = (over = {}) => ({
  active: false, removed: true, removedAt: serverTimestamp(), removedBy: 'admin1', ...over,
});

test('an admin removes a staff member; the entry stays, disabled, with who and when', async () => {
  await assertSucceeds(updateDoc(doc(as('admin1'), 'staffRoster/444444'), removal()));
  const d = (await getDoc(doc(as('admin1'), 'staffRoster/444444'))).data();
  if (d.removed !== true || d.active !== false || d.removedBy !== 'admin1' || !d.removedAt) {
    throw new Error('removal not recorded');
  }
});

test('a removed member loses their permissions at once, and cannot sign in again', async () => {
  await assertSucceeds(updateDoc(doc(as('admin1'), 'staffRoster/111111'), removal()));
  await assertFails(getDoc(doc(as('staff1'), 'reservations/mine')));
  await assertFails(updateDoc(doc(as('staff1'), 'reservations/mine'), { status: 'active' }));
  await assertFails(staffLogin('again', 'staff', '111111'));
});

test('a disabled member can be removed too', async () => {
  await assertSucceeds(updateDoc(doc(as('admin1'), 'staffRoster/333333'), removal()));
});

test('only an admin removes: staff and students are refused', async () => {
  await assertFails(updateDoc(doc(as('staff1'), 'staffRoster/444444'), removal({ removedBy: 'staff1' })));
  await assertFails(updateDoc(doc(as('alice'), 'staffRoster/444444'), removal({ removedBy: 'alice' })));
});

test('an admin cannot remove themselves', async () => {
  await assertFails(updateDoc(doc(as('admin1'), 'staffRoster/222222'), removal()));
});

test('a removal must be stamped with the admin and the server time', async () => {
  const db = as('admin1');
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal({ removedBy: 'someone' })));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal({ removedAt: Timestamp.fromMillis(Date.now() - 1000) })));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { removed: true, active: false }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal({ active: true })));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal({ removed: false })));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal({ role: 'admin' })));
});

test('there is no way back: a removed member cannot be enabled, removed again or given another flag', async () => {
  const db = as('admin1');
  await updateDoc(doc(db, 'staffRoster/444444'), removal());
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { active: true }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { removed: false }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), { removed: false, active: true }));
  await assertFails(updateDoc(doc(db, 'staffRoster/444444'), removal()));
  // the roster entry is never deleted
  await assertFails(deleteDoc(doc(db, 'staffRoster/444444')));
});

test('a new roster entry cannot be created already removed', async () => {
  await assertFails(setDoc(doc(as('admin1'), 'staffRoster/555555'),
    { fullName: 'Rita', role: 'staff', active: true, createdAt: serverTimestamp(), createdBy: 'admin1', removed: true }));
});

test('the shifts of a removed member stay readable by the admin', async () => {
  await seedClosedShift('staff1', 'Sam', '111111');
  await updateDoc(doc(as('admin1'), 'staffRoster/111111'), removal());
  await assertSucceeds(getDoc(doc(as('admin1'), 'shifts/c1')));
});

// What the app does when an admin removes a person who left a shift open:
// the removal, the shift closed at the same server time (stamped as an
// admin correction), and the open marker, in one transaction/batch.
const removeWithOpenShift = (uid = 'staff1', code = '111111', shiftId = 's1') => {
  const db = as('admin1');
  const batch = writeBatch(db);
  batch.update(doc(db, `staffRoster/${code}`), removal());
  batch.update(doc(db, `shifts/${shiftId}`), {
    endAt: serverTimestamp(), editedBy: 'admin1', editedByName: 'Ann', editedAt: serverTimestamp(),
  });
  batch.delete(doc(db, `openShifts/${uid}`));
  return batch.commit();
};

test('removing a person closes their open shift at the removal time, stamped by the admin', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertSucceeds(removeWithOpenShift());
  const s = (await getDoc(doc(as('admin1'), 'shifts/s1'))).data();
  const r = (await getDoc(doc(as('admin1'), 'staffRoster/111111'))).data();
  if (!s.endAt || s.editedBy !== 'admin1' || s.editedByName !== 'Ann') throw new Error('shift not closed by the admin');
  if (!s.endAt.isEqual(r.removedAt)) throw new Error('end time differs from the removal time');
  // the open marker is gone: nothing left open
  await env.withSecurityRulesDisabled(async (ctx) => {
    const m = await getDoc(doc(ctx.firestore(), 'openShifts/staff1'));
    if (m.exists()) throw new Error('marker still there');
  });
});

test('the closing of the shift needs the marker removed and the admin stamp', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  const db = as('admin1');
  const noMarker = writeBatch(db);
  noMarker.update(doc(db, 'staffRoster/111111'), removal());
  noMarker.update(doc(db, 'shifts/s1'), { endAt: serverTimestamp(), editedBy: 'admin1', editedByName: 'Ann', editedAt: serverTimestamp() });
  await assertFails(noMarker.commit());
  const noStamp = writeBatch(db);
  noStamp.update(doc(db, 'staffRoster/111111'), removal());
  noStamp.update(doc(db, 'shifts/s1'), { endAt: serverTimestamp() });
  noStamp.delete(doc(db, 'openShifts/staff1'));
  await assertFails(noStamp.commit());
});

test('a shift left on a break is closed too', async () => {
  await seedOpenShift('staff1', 'Sam', '111111');
  await assertSucceeds(pause('staff1'));
  await assertSucceeds(removeWithOpenShift());
});

// ---------- old accounts and the removed flag ----------
test('a staff member of an old roster entry (no removed field) reads their shifts and the work tasks', async () => {
  const { query, where } = await import('firebase/firestore');
  await env.withSecurityRulesDisabled(async (ctx) => {
    // exactly the shape of entries created before removing existed
    await setDoc(doc(ctx.firestore(), 'staffRoster/777777'),
      { fullName: 'Old', role: 'staff', active: true, createdAt: 1, createdBy: 'admin1' });
    await setDoc(doc(ctx.firestore(), 'users/old1'), { fullName: 'Old', role: 'staff' });
    await setDoc(doc(ctx.firestore(), 'users/old1/private/auth'), { code: '777777' });
  });
  const db = as('old1');
  await seedClosedShift('old1', 'Old', '777777', 'o1');
  await assertSucceeds(getDocs(query(collection(db, 'shifts'), where('uid', '==', 'old1'))));
  await assertSucceeds(getDocs(query(collection(db, 'reservations'), where('status', 'in', ['reserved', 'active']))));
  await assertSucceeds(getDoc(doc(db, 'openShifts/old1')));
  await assertSucceeds(openShift('old1', 'Old', '777777', 's9'));
});

test('a removed or disabled staff member is refused all of it, and the openShifts probe shows it', async () => {
  const { query, where } = await import('firebase/firestore');
  await updateDoc(doc(as('admin1'), 'staffRoster/111111'), removal());
  const db = as('staff1');
  await assertFails(getDocs(query(collection(db, 'shifts'), where('uid', '==', 'staff1'))));
  await assertFails(getDocs(query(collection(db, 'reservations'), where('status', 'in', ['reserved', 'active']))));
  await assertFails(getDoc(doc(db, 'openShifts/staff1')));
  await assertFails(getDoc(doc(as('disabled1'), 'openShifts/disabled1')));
  // an active staff member and an admin pass the probe
  await assertSucceeds(getDoc(doc(as('admin1'), 'openShifts/admin1')));
});

test('an account without its private login code is refused (very old accounts)', async () => {
  const { query, where } = await import('firebase/firestore');
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/nocode'), { fullName: 'No', role: 'staff' });
  });
  await assertFails(getDocs(query(collection(as('nocode'), 'shifts'), where('uid', '==', 'nocode'))));
  await assertFails(getDoc(doc(as('nocode'), 'openShifts/nocode')));
});

// ---------- basket bookings (reservationGroups) ----------
// What the app does to confirm a basket: the group, every reservation and
// every unit entry, in one batch (a transaction in the app).
const UNITS = ['L-07', 'L-08', 'L-09', 'L-10'];
const groupDoc = (ids, over = {}) => ({
  userId: 'alice', userName: 'Alice', startDate: '2026-12-20', endDate: '2026-12-26',
  days: 7, reservationIds: ids, count: ids.length, createdAt: serverTimestamp(), ...over,
});
const bookGroup = (gid, ids, { uid = 'alice', group = {}, res = {}, perRes = {} } = {}) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, `reservationGroups/${gid}`), groupDoc(ids, group));
  ids.forEach((id, i) => {
    batch.set(doc(db, `reservations/${id}`),
      resDoc({ unitId: UNITS[i], groupId: gid, userId: uid, ...res, ...(perRes[id] ?? {}) }));
    const base = UNITS[i] === 'L-07' ? [entry('other', '2026-12-01', '2026-12-03')] : [];
    batch.update(doc(db, `units/${UNITS[i]}`), { bookings: [...base, entry(id)], updatedAt: serverTimestamp() });
  });
  return batch.commit();
};

test('a basket of 1, 2 or 3 devices is created in one transaction', async () => {
  await assertSucceeds(bookGroup('g1', ['a1', 'a2', 'a3']));
  const g = (await getDoc(doc(as('alice'), 'reservationGroups/g1'))).data();
  if (g.count !== 3 || g.reservationIds.length !== 3) throw new Error('group not stored');
});

test('a basket of one and of two devices', async () => {
  await assertSucceeds(bookGroup('g2', ['b1']));
});

test('a basket of two devices', async () => {
  await assertSucceeds(bookGroup('g3', ['c1', 'c2']));
});

test('four devices are refused', async () => {
  await assertFails(bookGroup('g4', ['d1', 'd2', 'd3', 'd4']));
});

test('an empty group is refused', async () => {
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservationGroups/g5'), groupDoc([]));
  await assertFails(batch.commit());
});

test('one wrongly priced device fails the whole basket (all or nothing)', async () => {
  await assertFails(bookGroup('g6', ['e1', 'e2'], { perRes: { e2: { dailyPrice: 1, payment: payOf({ totalAmount: 7, schedule: [{ number: 1, amount: 7, paid: false, paidAt: null }] }) } } }));
  await assertFails(bookGroup('g7', ['f1', 'f2'], { perRes: { f2: { payment: payOf({ depositAmount: 0 }) } } }));
  await assertFails(bookGroup('g8', ['h1', 'h2'], { perRes: { h1: { days: 3 } } }));
});

test('the group belongs to the student who books it', async () => {
  // bob creates a group in alice's name
  const db = as('bob');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservationGroups/g9'), groupDoc(['i1']));
  batch.set(doc(db, 'reservations/i1'), resDoc({ groupId: 'g9', userId: 'alice' }));
  await assertFails(batch.commit());
  // alice puts bob's reservation into her group
  await assertFails(bookGroup('g10', ['j1', 'j2'], { perRes: { j2: { userId: 'bob' } } }));
});

test('the group and its reservations must share the dates and days', async () => {
  await assertFails(bookGroup('g11', ['k1'], { group: { endDate: '2026-12-27', days: 8 } }));
  await assertFails(bookGroup('g12', ['l1'], { group: { days: 6 } }));
  await assertFails(bookGroup('g13', ['m1'], { group: { startDate: '2026-12-21', endDate: '2026-12-27' } }));
});

test('the group lists exactly its reservations', async () => {
  // lists a reservation that does not exist
  const db = as('alice');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservationGroups/g14'), groupDoc(['n1', 'ghost']));
  batch.set(doc(db, 'reservations/n1'), resDoc({ groupId: 'g14' }));
  batch.update(doc(db, 'units/L-07'), { bookings: [entry('other', '2026-12-01', '2026-12-03'), entry('n1')] });
  await assertFails(batch.commit());
  // a repeated id
  await assertFails(bookGroup('g15', ['o1', 'o1']));
  // count that does not match
  await assertFails(bookGroup('g16', ['p1', 'p2'], { group: { count: 1 } }));
});

test('a reservation cannot name a group that does not list it', async () => {
  // a reservation tagged with alice's existing group by bob
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'reservationGroups/old'), groupDoc(['x1']));
  });
  const db = as('bob');
  const batch = writeBatch(db);
  batch.set(doc(db, 'reservations/q1'), resDoc({ userId: 'bob', groupId: 'old' }));
  batch.update(doc(db, 'units/L-08'), { bookings: [entry('q1')] });
  await assertFails(batch.commit());
  // and with a group that does not exist at all
  const b2 = writeBatch(db);
  b2.set(doc(db, 'reservations/q2'), resDoc({ userId: 'bob', groupId: 'nope' }));
  b2.update(doc(db, 'units/L-08'), { bookings: [entry('q2')] });
  await assertFails(b2.commit());
});

test('a group document cannot be created on its own, with extra fields, or twice', async () => {
  await assertFails(setDoc(doc(as('alice'), 'reservationGroups/r1'), groupDoc(['mine'])));
  await assertFails(bookGroup('g17', ['s1'], { group: { total: 1 } }));
  await assertSucceeds(bookGroup('g18', ['t1']));
  await assertFails(setDoc(doc(as('alice'), 'reservationGroups/g18'), groupDoc(['t1'])));
});

test('groups are readable by their student and staff only, and never changed or deleted', async () => {
  await assertSucceeds(bookGroup('g19', ['u1']));
  await assertSucceeds(getDoc(doc(as('alice'), 'reservationGroups/g19')));
  await assertSucceeds(getDoc(doc(as('staff1'), 'reservationGroups/g19')));
  await assertSucceeds(getDoc(doc(as('admin1'), 'reservationGroups/g19')));
  await assertFails(getDoc(doc(as('bob'), 'reservationGroups/g19')));
  await assertFails(updateDoc(doc(as('alice'), 'reservationGroups/g19'), { count: 2 }));
  await assertFails(updateDoc(doc(as('staff1'), 'reservationGroups/g19'), { count: 2 }));
  await assertFails(deleteDoc(doc(as('alice'), 'reservationGroups/g19')));
  await assertFails(deleteDoc(doc(as('admin1'), 'reservationGroups/g19')));
});

test('staff hand over every reservation of a group in one batch; a student cannot', async () => {
  await assertSucceeds(bookGroup('g20', ['v1', 'v2']));
  const staff = as('staff1');
  const batch = writeBatch(staff);
  ['v1', 'v2'].forEach((id) => batch.update(doc(staff, `reservations/${id}`), { status: 'active' }));
  await assertSucceeds(batch.commit());
  await assertFails(updateDoc(doc(as('alice'), 'reservations/v1'), { status: 'returned' }));
});

test('a single booking without a group still works', async () => {
  await assertSucceeds(book('single1', {}));
});

// ---------- F11: favourites ----------
const fav = (uid, model = 'latitude-5440') => `users/${uid}/favorites/${model}`;
const favDoc = (over = {}) => ({ notifyWhenAvailable: true, createdAt: serverTimestamp(), notifiedAt: null, ...over });

test('a student creates, reads, updates and deletes their own favourite', async () => {
  const db = as('alice');
  await assertSucceeds(setDoc(doc(db, fav('alice')), favDoc()));
  await assertSucceeds(getDoc(doc(db, fav('alice'))));
  await assertSucceeds(updateDoc(doc(db, fav('alice')), { notifyWhenAvailable: false, notifiedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(db, fav('alice')), { notifyWhenAvailable: true, notifiedAt: null }));
  await assertSucceeds(deleteDoc(doc(db, fav('alice'))));
});

test("a student reads and writes nobody else's favourites", async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), fav('alice')), { notifyWhenAvailable: true, createdAt: new Date(), notifiedAt: null });
  });
  const bob = as('bob');
  await assertFails(getDoc(doc(bob, fav('alice'))));
  await assertFails(setDoc(doc(bob, fav('alice', 'cheap')), favDoc()));
  await assertFails(updateDoc(doc(bob, fav('alice')), { notifyWhenAvailable: false }));
  await assertFails(deleteDoc(doc(bob, fav('alice'))));
});

test("staff and admins neither read nor write a student's favourites, nor keep their own", async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), fav('alice')), { notifyWhenAvailable: true, createdAt: new Date(), notifiedAt: null });
  });
  for (const who of ['staff1', 'admin1']) {
    const db = as(who);
    await assertFails(getDoc(doc(db, fav('alice'))));
    await assertFails(setDoc(doc(db, fav('alice', 'cheap')), favDoc()));
    await assertFails(updateDoc(doc(db, fav('alice')), { notifyWhenAvailable: false }));
    await assertFails(deleteDoc(doc(db, fav('alice'))));
    await assertFails(setDoc(doc(db, fav(who)), favDoc()));
  }
});

test('signed-out users have no access to favourites', async () => {
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), fav('alice'))));
});

test('a favourite must have the right shape and an existing model', async () => {
  const db = as('alice');
  await assertFails(setDoc(doc(db, fav('alice')), favDoc({ extra: 1 })));
  await assertFails(setDoc(doc(db, fav('alice')), favDoc({ notifyWhenAvailable: 'yes' })));
  await assertFails(setDoc(doc(db, fav('alice')), favDoc({ createdAt: new Date('2020-01-01') })));
  await assertFails(setDoc(doc(db, fav('alice')), favDoc({ notifiedAt: serverTimestamp() })));
  await assertFails(setDoc(doc(db, fav('alice', 'no-such-model')), favDoc()));
});

test('only the alert flag and notifiedAt can change on a favourite', async () => {
  const db = as('alice');
  await assertSucceeds(setDoc(doc(db, fav('alice')), favDoc()));
  await assertFails(updateDoc(doc(db, fav('alice')), { createdAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(db, fav('alice')), { notifyWhenAvailable: 'no' }));
  await assertFails(updateDoc(doc(db, fav('alice')), { notifiedAt: new Date('2020-01-01') }));
  await assertFails(updateDoc(doc(db, fav('alice')), { other: 1 }));
});

// ---------- F12: chat with the staff ----------
const NAMES = { alice: 'Alice', bob: 'Bob', staff1: 'Sam', admin1: 'Ann', disabled1: 'Dan' };
const ROLES = { alice: 'student', bob: 'student', staff1: 'staff', admin1: 'admin', disabled1: 'staff' };
const msgData = (who, text, over = {}) => ({
  text, senderUid: who, senderName: NAMES[who], senderRole: ROLES[who],
  createdAt: serverTimestamp(), ...over,
});
// What the app does: the chat summary and the message in ONE batch.
// who writes in the chat of student `chatUid`; `first` creates the chat.
const sendChat = (who, chatUid, text, { first = false, msg = {}, chat = {}, skipChat = false, id = 'm1' } = {}) => {
  const db = as(who);
  const batch = writeBatch(db);
  const preview = text.length <= 100 ? text : text.slice(0, 100);
  if (!skipChat) {
    if (first) {
      batch.set(doc(db, `chats/${chatUid}`), {
        studentName: NAMES[chatUid], lastMessageAt: serverTimestamp(), lastMessageText: preview,
        unreadByStaff: 1, unreadByStudent: 0, status: 'open', ...chat });
    } else if (who === chatUid) {
      batch.update(doc(db, `chats/${chatUid}`), {
        lastMessageAt: serverTimestamp(), lastMessageText: preview, unreadByStaff: increment(1), status: 'open', ...chat });
    } else {
      batch.update(doc(db, `chats/${chatUid}`), {
        lastMessageAt: serverTimestamp(), lastMessageText: preview, unreadByStudent: increment(1), unreadByStaff: 0, ...chat });
    }
  }
  batch.set(doc(db, `chats/${chatUid}/messages/${id}`), msgData(who, text, msg));
  return batch.commit();
};
const seedChat = (over = {}) => env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'chats/alice'), { studentName: 'Alice', lastMessageAt: new Date(), lastMessageText: 'hi',
    unreadByStaff: 1, unreadByStudent: 0, status: 'open', ...over });
  await setDoc(doc(db, 'chats/alice/messages/old'), { text: 'hi', senderUid: 'alice', senderName: 'Alice',
    senderRole: 'student', createdAt: new Date() });
});

test('a student starts the chat and writes again; staff and admin reply', async () => {
  await assertSucceeds(sendChat('alice', 'alice', 'Hello', { first: true }));
  await assertSucceeds(sendChat('alice', 'alice', 'Is the laptop ready?', { id: 'm2' }));
  await assertSucceeds(sendChat('staff1', 'alice', 'Yes, come at 10', { id: 'm3' }));
  await assertSucceeds(sendChat('admin1', 'alice', 'Admin here', { id: 'm4' }));
  const chat = (await getDoc(doc(as('alice'), 'chats/alice'))).data();
  if (chat.unreadByStaff !== 0 || chat.unreadByStudent !== 2) throw new Error('counters ' + JSON.stringify(chat));
});

test('a student reads and writes only their own chat', async () => {
  await seedChat();
  await assertSucceeds(getDoc(doc(as('alice'), 'chats/alice')));
  await assertSucceeds(getDocs(collection(as('alice'), 'chats/alice/messages')));
  await assertFails(getDoc(doc(as('bob'), 'chats/alice')));
  await assertFails(getDocs(collection(as('bob'), 'chats/alice/messages')));
  await assertFails(sendChat('bob', 'alice', 'hi from bob'));
  await assertFails(sendChat('bob', 'alice', 'hi', { first: true, id: 'x' }));
  await assertFails(getDocs(collection(as('bob'), 'chats')));
});

test('staff and admin read every chat; a disabled staff member reads and writes none', async () => {
  await seedChat();
  await assertSucceeds(getDoc(doc(as('staff1'), 'chats/alice')));
  await assertSucceeds(getDocs(collection(as('admin1'), 'chats')));
  await assertSucceeds(getDocs(collection(as('staff1'), 'chats/alice/messages')));
  await assertFails(getDoc(doc(as('disabled1'), 'chats/alice')));
  await assertFails(getDocs(collection(as('disabled1'), 'chats')));
  await assertFails(getDocs(collection(as('disabled1'), 'chats/alice/messages')));
  await assertFails(sendChat('disabled1', 'alice', 'reply'));
  await assertFails(updateDoc(doc(as('disabled1'), 'chats/alice'), { unreadByStaff: 0 }));
});

test('nobody sends in somebody else\'s name or with a role that is not theirs', async () => {
  await seedChat();
  await assertFails(sendChat('alice', 'alice', 'I am staff', { msg: { senderRole: 'staff' } }));
  await assertFails(sendChat('alice', 'alice', 'I am admin', { msg: { senderRole: 'admin' } }));
  await assertFails(sendChat('alice', 'alice', 'as bob', { msg: { senderUid: 'bob' } }));
  await assertFails(sendChat('alice', 'alice', 'as sam', { msg: { senderName: 'Sam' } }));
  await assertFails(sendChat('staff1', 'alice', 'I am admin', { msg: { senderRole: 'admin' } }));
  await assertFails(sendChat('staff1', 'alice', 'I am a student', { msg: { senderRole: 'student' } }));
  await assertFails(sendChat('admin1', 'alice', 'as staff', { msg: { senderRole: 'staff' } }));
  await assertFails(sendChat('staff1', 'alice', 'as ann', { msg: { senderUid: 'admin1', senderName: 'Ann' } }));
  await assertSucceeds(sendChat('staff1', 'alice', 'honest reply'));
});

test('a message has 1 to 1000 characters', async () => {
  await seedChat();
  await assertFails(sendChat('alice', 'alice', ''));
  await assertSucceeds(sendChat('alice', 'alice', 'x', { id: 'a' }));
  await assertSucceeds(sendChat('alice', 'alice', 'y'.repeat(1000), { id: 'b' }));
  await assertFails(sendChat('alice', 'alice', 'z'.repeat(1001), { id: 'c' }));
  await assertFails(sendChat('staff1', 'alice', 'z'.repeat(1001), { id: 'd' }));
});

test('the time is the server time', async () => {
  await seedChat();
  await assertFails(sendChat('alice', 'alice', 'old', { msg: { createdAt: new Date('2020-01-01') } }));
  await assertFails(sendChat('alice', 'alice', 'old', { chat: { lastMessageAt: new Date('2020-01-01') } }));
  await assertFails(sendChat('staff1', 'alice', 'future', { msg: { createdAt: Timestamp.fromDate(new Date('2099-01-01')) } }));
});

test('messages are never edited or deleted', async () => {
  await seedChat();
  for (const who of ['alice', 'staff1', 'admin1']) {
    await assertFails(updateDoc(doc(as(who), 'chats/alice/messages/old'), { text: 'changed' }));
    await assertFails(deleteDoc(doc(as(who), 'chats/alice/messages/old')));
  }
  await assertFails(deleteDoc(doc(as('alice'), 'chats/alice')));
  await assertFails(deleteDoc(doc(as('admin1'), 'chats/alice')));
});

test('an attached booking must be the student\'s own', async () => {
  await seedChat();
  await assertSucceeds(sendChat('alice', 'alice', 'about this', { msg: { reservationId: 'mine' }, id: 'r1' }));
  await assertFails(sendChat('alice', 'alice', 'about his', { msg: { reservationId: 'other' }, id: 'r2' }));
  await assertFails(sendChat('alice', 'alice', 'ghost', { msg: { reservationId: 'nope' }, id: 'r3' }));
  await assertSucceeds(sendChat('staff1', 'alice', 'I see it', { msg: { reservationId: 'mine' }, id: 'r4' }));
  await assertFails(sendChat('staff1', 'alice', 'other student', { msg: { reservationId: 'other' }, id: 'r5' }));
});

test('a message needs the chat summary in the same batch, and they must agree', async () => {
  await seedChat();
  await assertFails(sendChat('alice', 'alice', 'alone', { skipChat: true }));
  await assertFails(sendChat('alice', 'alice', 'real text', { chat: { lastMessageText: 'something else' } }));
  await assertFails(sendChat('alice', 'alice', 'extra', { msg: { extra: 1 } }));
  await assertSucceeds(sendChat('alice', 'alice', 'a'.repeat(300), { id: 'long' }));
});

test('read marks, resolve and reopen', async () => {
  await seedChat({ unreadByStudent: 2 });
  // students and staff clear only their own counter
  await assertSucceeds(updateDoc(doc(as('alice'), 'chats/alice'), { unreadByStudent: 0 }));
  await assertFails(updateDoc(doc(as('alice'), 'chats/alice'), { unreadByStaff: 0 }));
  await assertFails(updateDoc(doc(as('alice'), 'chats/alice'), { unreadByStudent: 5 }));
  await assertSucceeds(updateDoc(doc(as('staff1'), 'chats/alice'), { unreadByStaff: 0 }));
  await assertFails(updateDoc(doc(as('staff1'), 'chats/alice'), { unreadByStudent: 7 }));
  // only staff resolve
  await assertSucceeds(updateDoc(doc(as('staff1'), 'chats/alice'), { status: 'resolved' }));
  await assertFails(updateDoc(doc(as('alice'), 'chats/alice'), { status: 'open' }));
  await assertFails(updateDoc(doc(as('staff1'), 'chats/alice'), { status: 'weird' }));
  await assertFails(updateDoc(doc(as('bob'), 'chats/alice'), { status: 'resolved' }));
  await assertFails(updateDoc(doc(as('alice'), 'chats/alice'), { studentName: 'Someone' }));
  // a new message from the student reopens it
  await assertSucceeds(sendChat('alice', 'alice', 'one more thing'));
  const chat = (await getDoc(doc(as('alice'), 'chats/alice'))).data();
  if (chat.status !== 'open') throw new Error('not reopened');
});

test('a student cannot mark their own chat resolved while writing', async () => {
  await seedChat();
  await assertFails(sendChat('alice', 'alice', 'trick', { chat: { status: 'resolved' } }));
  await assertFails(sendChat('alice', 'alice', 'trick2', { chat: { unreadByStaff: 0 } }));
});

test('the chat is created only by its student, with the right start values', async () => {
  await assertFails(sendChat('staff1', 'alice', 'hi', { first: true }));
  await assertFails(sendChat('alice', 'alice', 'hi', { first: true, chat: { unreadByStaff: 9 } }));
  await assertFails(sendChat('alice', 'alice', 'hi', { first: true, chat: { studentName: 'Bob' } }));
  await assertFails(sendChat('alice', 'alice', 'hi', { first: true, chat: { status: 'resolved' } }));
  await assertSucceeds(sendChat('alice', 'alice', 'hi', { first: true }));
});
