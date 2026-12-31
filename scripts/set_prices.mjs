// Sprint 02 (F7): adds `dailyPrice` and `deviceValue` (whole shekels) to the
// existing catalog models. Only these two fields are written (merge update);
// nothing is deleted and no other field changes.
//
//   node scripts/set_prices.mjs            -> dry run, prints what would change
//   node scripts/set_prices.mjs --apply    -> writes the prices
//
// The prices come from scripts/seed_catalog_data.json (regenerate it with
//   flutter test test/tool/export_seed_test.dart ). A model that already has
// both fields is skipped, so prices edited later by hand are kept.
//
// Setup: see migrate_i18n.mjs (GOOGLE_APPLICATION_CREDENTIALS, key outside the repo).

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const apply = process.argv.includes('--apply');
initializeApp({ credential: applicationDefault(), projectId: 'labai-tracker' });
const db = getFirestore();

const models = JSON.parse(
  readFileSync(new URL('./seed_catalog_data.json', import.meta.url), 'utf8'),
).filter((d) => d.collection === 'models');

const refs = models.map((m) => db.collection('models').doc(m.id));
const snaps = await db.getAll(...refs);
const todo = [];
snaps.forEach((snap, i) => {
  if (!snap.exists) return;
  const cur = snap.data();
  if (cur.dailyPrice > 0 && cur.deviceValue > 0) return; // 0 counts as missing
  todo.push({ ref: snap.ref, id: models[i].id,
    dailyPrice: models[i].data.dailyPrice, deviceValue: models[i].data.deviceValue });
});

console.log(`${apply ? 'APPLY' : 'DRY RUN'}: ${models.length} models in the seed, ` +
  `${todo.length} need prices`);
for (const t of todo) console.log(`  ${t.id}: ${t.dailyPrice} ₪/day, device ${t.deviceValue} ₪`);

if (!apply) {
  console.log('\nNothing was written. Run with --apply to write the prices.');
  process.exit(0);
}
for (let i = 0; i < todo.length; i += 400) {
  const batch = db.batch();
  for (const t of todo.slice(i, i + 400)) {
    batch.update(t.ref, { dailyPrice: t.dailyPrice, deviceValue: t.deviceValue });
  }
  await batch.commit();
}
console.log('Done.');
