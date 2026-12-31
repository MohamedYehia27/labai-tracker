// Writes the sample catalog (categories, models, units, branches) to Firestore.
//
//   node scripts/seed_catalog.mjs            -> dry run, only prints the plan
//   node scripts/seed_catalog.mjs --apply    -> creates the missing documents
//
// Safe to run twice: every document has a fixed id, and a document that
// already exists is skipped (never overwritten), so unit statuses changed by
// borrowing and returning are kept.
//
// The data comes from scripts/seed_catalog_data.json, generated from
// lib/data/catalog_seed.dart (flutter test test/tool/export_seed_test.dart).
//
// Setup (once, outside this repository): see migrate_i18n.mjs. Set
// GOOGLE_APPLICATION_CREDENTIALS to a service-account key kept OUTSIDE the repo.

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const apply = process.argv.includes('--apply');
initializeApp({ credential: applicationDefault(), projectId: 'labai-tracker' });
const db = getFirestore();

const docs = JSON.parse(
  readFileSync(new URL('./seed_catalog_data.json', import.meta.url), 'utf8'),
);

const refs = docs.map((d) => db.collection(d.collection).doc(d.id));
const existing = new Set();
for (let i = 0; i < refs.length; i += 300) {
  const snaps = await db.getAll(...refs.slice(i, i + 300));
  for (const s of snaps) if (s.exists) existing.add(s.ref.path);
}

const toCreate = docs.filter((d, i) => !existing.has(refs[i].path));
const counts = {};
for (const d of toCreate) counts[d.collection] = (counts[d.collection] ?? 0) + 1;

console.log(`${apply ? 'APPLY' : 'DRY RUN'}: ${docs.length} documents in the seed, ` +
  `${existing.size} already exist (skipped), ${toCreate.length} to create`);
for (const [c, n] of Object.entries(counts)) console.log(`  ${c}: ${n}`);

if (!apply) {
  console.log('\nNothing was written. Run with --apply to create them.');
  process.exit(0);
}

for (let i = 0; i < toCreate.length; i += 400) {
  const batch = db.batch();
  for (const d of toCreate.slice(i, i + 400)) {
    const data = d.collection === 'units'
      ? { ...d.data, updatedAt: FieldValue.serverTimestamp() }
      : d.data;
    batch.create(db.collection(d.collection).doc(d.id), data);
  }
  await batch.commit();
}
console.log('Done.');
