// Migrates Firestore text fields to the multilingual {en, ar, he} shape.
//
//   node scripts/migrate_i18n.mjs            -> dry run, only prints the plan
//   node scripts/migrate_i18n.mjs --apply    -> backs up to backup/ first, then writes
//
// What it changes (nothing is deleted, existing fields stay as they are):
//   items       nameI18n, shelfI18n, components[].nameI18n   (the Hebrew text is kept as "he")
//   loans       itemNameI18n (copied from the item, so old loans show in every language)
//   categories  name  -> {en, ar, he}      (only if it is still a plain string)
//   branches    name, hours, location -> {en, ar, he}  (same rule)
//   models      tags, boxContents -> lists of {en, ar, he}  (same rule)
//
// Setup (once, outside this repository):
//   npm install firebase-admin   (in any folder, or here without committing)
//   set GOOGLE_APPLICATION_CREDENTIALS to a service-account key for the project
//   `labai-tracker`. NEVER put that key file inside this repository.

import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const apply = process.argv.includes('--apply');
initializeApp({ credential: applicationDefault(), projectId: 'labai-tracker' });
const db = getFirestore();

// Known texts in the three languages. Keys: English text.
const DICT = {
  "AI / GPU": {
    "en": "AI / GPU",
    "ar": "ذكاء اصطناعي / GPU",
    "he": "AI / GPU"
  },
  "Lightweight": {
    "en": "Lightweight",
    "ar": "خفيف الوزن",
    "he": "קל משקל"
  },
  "iOS dev": {
    "en": "iOS dev",
    "ar": "تطوير iOS",
    "he": "פיתוח iOS"
  },
  "Linux-ready": {
    "en": "Linux-ready",
    "ar": "جاهز لـ Linux",
    "he": "מוכן ללינוקס"
  },
  "Office": {
    "en": "Office",
    "ar": "مكتبي",
    "he": "משרדי"
  },
  "Beginner": {
    "en": "Beginner",
    "ar": "للمبتدئين",
    "he": "למתחילים"
  },
  "IoT": {
    "en": "IoT",
    "ar": "إنترنت الأشياء",
    "he": "אינטרנט הדברים"
  },
  "Embedded": {
    "en": "Embedded",
    "ar": "أنظمة مدمجة",
    "he": "מערכות משובצות"
  },
  "Laptop": {
    "en": "Laptop",
    "ar": "حاسوب محمول",
    "he": "מחשב נייד"
  },
  "Charger": {
    "en": "Charger",
    "ar": "شاحن",
    "he": "מטען"
  },
  "Charger 130 W": {
    "en": "Charger 130 W",
    "ar": "شاحن 130 واط",
    "he": "מטען 130W"
  },
  "USB-C cable": {
    "en": "USB-C cable",
    "ar": "كابل USB-C",
    "he": "כבל USB-C"
  },
  "USB-C dock": {
    "en": "USB-C dock",
    "ar": "محطة توصيل USB-C",
    "he": "תחנת עגינה USB-C"
  },
  "Carry sleeve": {
    "en": "Carry sleeve",
    "ar": "جراب حمل",
    "he": "נרתיק נשיאה"
  },
  "MagSafe charger": {
    "en": "MagSafe charger",
    "ar": "شاحن MagSafe",
    "he": "מטען MagSafe"
  },
  "Computer": {
    "en": "Computer",
    "ar": "حاسوب",
    "he": "מחשב"
  },
  "Keyboard": {
    "en": "Keyboard",
    "ar": "لوحة مفاتيح",
    "he": "מקלדת"
  },
  "Mouse": {
    "en": "Mouse",
    "ar": "فأرة",
    "he": "עכבר"
  },
  "Power cable": {
    "en": "Power cable",
    "ar": "كابل الطاقة",
    "he": "כבל חשמל"
  },
  "Board": {
    "en": "Board",
    "ar": "لوحة",
    "he": "לוח"
  },
  "USB cable": {
    "en": "USB cable",
    "ar": "كابل USB",
    "he": "כבל USB"
  },
  "Quick-start card": {
    "en": "Quick-start card",
    "ar": "بطاقة البدء السريع",
    "he": "כרטיס הפעלה מהירה"
  },
  "Sensor module": {
    "en": "Sensor module",
    "ar": "وحدة الحساس",
    "he": "מודול חיישן"
  },
  "Dupont cables": {
    "en": "Dupont cables",
    "ar": "أسلاك دوبونت",
    "he": "כבלי דופונט"
  },
  "Instrument": {
    "en": "Instrument",
    "ar": "الجهاز",
    "he": "מכשיר"
  },
  "Probes": {
    "en": "Probes",
    "ar": "مجسّات",
    "he": "בדיקים"
  },
  "Item": {
    "en": "Item",
    "ar": "الصنف",
    "he": "פריט"
  },
  "Arduino Uno R3": {
    "en": "Arduino Uno R3",
    "ar": "لوحة Arduino Uno R3",
    "he": "לוח Arduino Uno R3"
  },
  "Breadboard": {
    "en": "Breadboard",
    "ar": "لوحة تجارب",
    "he": "מטריצת חיבורים"
  },
  "Jumper wires ×20": {
    "en": "Jumper wires ×20",
    "ar": "أسلاك توصيل ×20",
    "he": "כבלי חיבור ×20"
  },
  "LEDs ×5": {
    "en": "LEDs ×5",
    "ar": "صمامات LED ×5",
    "he": "נורות LED ×5"
  },
  "Resistors ×10": {
    "en": "Resistors ×10",
    "ar": "مقاومات ×10",
    "he": "נגדים ×10"
  },
  "Push buttons ×2": {
    "en": "Push buttons ×2",
    "ar": "أزرار ضغط ×2",
    "he": "לחצנים ×2"
  },
  "Potentiometer": {
    "en": "Potentiometer",
    "ar": "مقاوم متغيّر",
    "he": "פוטנציומטר"
  },
  "Buzzer": {
    "en": "Buzzer",
    "ar": "صفّارة",
    "he": "זמזם"
  },
  "Temperature sensor ×2": {
    "en": "Temperature sensor ×2",
    "ar": "حساس حرارة ×2",
    "he": "חיישן טמפרטורה ×2"
  },
  "9V battery clip": {
    "en": "9V battery clip",
    "ar": "مشبك بطارية 9 فولت",
    "he": "מהדק סוללה 9V"
  },
  "LCD 16×2": {
    "en": "LCD 16×2",
    "ar": "شاشة LCD 16×2",
    "he": "מסך LCD 16×2"
  },
  "Raspberry Pi 5": {
    "en": "Raspberry Pi 5",
    "ar": "Raspberry Pi 5",
    "he": "Raspberry Pi 5"
  },
  "Power supply 27 W": {
    "en": "Power supply 27 W",
    "ar": "مزوّد طاقة 27 واط",
    "he": "ספק כוח 27W"
  },
  "microSD card": {
    "en": "microSD card",
    "ar": "بطاقة microSD",
    "he": "כרטיס microSD"
  },
  "Case": {
    "en": "Case",
    "ar": "علبة حماية",
    "he": "מארז"
  },
  "HDMI cable": {
    "en": "HDMI cable",
    "ar": "كابل HDMI",
    "he": "כבל HDMI"
  },
  "37 sensor modules": {
    "en": "37 sensor modules",
    "ar": "37 وحدة حساس",
    "he": "37 מודולי חיישנים"
  },
  "Storage box": {
    "en": "Storage box",
    "ar": "علبة تخزين",
    "he": "קופסת אחסון"
  },
  "Oscilloscope": {
    "en": "Oscilloscope",
    "ar": "راسم الذبذبات",
    "he": "אוסצילוסקופ"
  },
  "Probes ×4": {
    "en": "Probes ×4",
    "ar": "مجسّات ×4",
    "he": "בדיקים ×4"
  },
  "Multimeter": {
    "en": "Multimeter",
    "ar": "مقياس متعدد",
    "he": "מולטימטר"
  },
  "Test leads": {
    "en": "Test leads",
    "ar": "أسلاك الاختبار",
    "he": "כבלי בדיקה"
  },
  "Crocodile clips": {
    "en": "Crocodile clips",
    "ar": "مشابك تمساح",
    "he": "קליפסים"
  },
  "Basic Arduino kit": {
    "en": "Basic Arduino kit",
    "ar": "طقم Arduino الأساسي",
    "he": "ערכת ארדואינו בסיסית"
  },
  "Arduino kit with sensors": {
    "en": "Arduino kit with sensors",
    "ar": "طقم Arduino مع حساسات",
    "he": "ערכת ארדואינו עם חיישנים"
  },
  "Sensor kit": {
    "en": "Sensor kit",
    "ar": "طقم الحساسات",
    "he": "ערכת חיישנים"
  },
  "Raspberry Pi kit": {
    "en": "Raspberry Pi kit",
    "ar": "طقم Raspberry Pi",
    "he": "ערכת רספברי פיי"
  },
  "Dell Latitude laptop": {
    "en": "Dell Latitude laptop",
    "ar": "حاسوب Dell Latitude المحمول",
    "he": "מחשב נייד Dell Latitude"
  },
  "Workstation with graphics card": {
    "en": "Workstation with graphics card",
    "ar": "محطة عمل ببطاقة رسوميات",
    "he": "תחנת עבודה עם כרטיס גרפי"
  },
  "Shelf B1": {
    "en": "Shelf B1",
    "ar": "الرف B1",
    "he": "מדף B1"
  },
  "Shelf B2": {
    "en": "Shelf B2",
    "ar": "الرف B2",
    "he": "מדף B2"
  },
  "Shelf C1": {
    "en": "Shelf C1",
    "ar": "الرف C1",
    "he": "מדף C1"
  },
  "Shelf C2": {
    "en": "Shelf C2",
    "ar": "الرف C2",
    "he": "מדף C2"
  },
  "Laptop cabinet 1": {
    "en": "Laptop cabinet 1",
    "ar": "خزانة الحواسيب 1",
    "he": "ארון מחשבים 1"
  },
  "Desk 4": {
    "en": "Desk 4",
    "ar": "المكتب 4",
    "he": "עמדה 4"
  },
  "Arduino Uno board": {
    "en": "Arduino Uno board",
    "ar": "لوحة Arduino Uno",
    "he": "לוח ארדואינו Uno"
  },
  "Jumper wires": {
    "en": "Jumper wires",
    "ar": "أسلاك توصيل",
    "he": "כבלי חיבור"
  },
  "Temperature sensor": {
    "en": "Temperature sensor",
    "ar": "حساس حرارة",
    "he": "חיישן טמפרטורה"
  },
  "Ultrasonic distance sensor": {
    "en": "Ultrasonic distance sensor",
    "ar": "حساس مسافة بالموجات فوق الصوتية",
    "he": "חיישן מרחק אולטרסוני"
  },
  "Motion sensor": {
    "en": "Motion sensor",
    "ar": "حساس حركة",
    "he": "חיישן תנועה"
  },
  "Light sensor": {
    "en": "Light sensor",
    "ar": "حساس ضوء",
    "he": "חיישן אור"
  },
  "Resistors": {
    "en": "Resistors",
    "ar": "مقاومات",
    "he": "נגדים"
  },
  "Raspberry Pi 4 board": {
    "en": "Raspberry Pi 4 board",
    "ar": "لوحة Raspberry Pi 4",
    "he": "לוח רספברי פיי 4"
  },
  "Power supply": {
    "en": "Power supply",
    "ar": "مزوّد طاقة",
    "he": "ספק כוח"
  },
  "Memory card": {
    "en": "Memory card",
    "ar": "بطاقة ذاكرة",
    "he": "כרטיס זיכרון"
  }
};

const hebrew = /[\u0590-\u05FF]/;
const byHe = new Map(Object.values(DICT).map((t) => [t.he, t]));
const byEn = new Map(Object.values(DICT).map((t) => [t.en, t]));
const unknown = new Set();

/** String or map -> {en, ar, he}. Hebrew text stays as "he". */
function toI18n(value) {
  if (value && typeof value === 'object') return value; // already migrated
  if (typeof value !== 'string' || value === '') return null;
  const known = hebrew.test(value) ? byHe.get(value) : byEn.get(value);
  if (known) return { ...known };
  unknown.add(value);
  // No translation known: keep the text in its own language, and use it as the
  // fallback for the others so the app never shows an empty label.
  return hebrew.test(value)
    ? { he: value, en: value, ar: value }
    : { en: value, ar: value, he: value };
}

const plan = [];   // { ref, data }
const backup = {}; // collection -> [{ id, data }]

async function load(name) {
  const snap = await db.collection(name).get();
  backup[name] = snap.docs.map((d) => ({ id: d.id, data: d.data() }));
  return snap.docs;
}

// items
const itemI18n = new Map();
for (const doc of await load('items')) {
  const d = doc.data();
  const update = {};
  if (!d.nameI18n && d.name) update.nameI18n = toI18n(d.name);
  if (!d.shelfI18n && d.shelf) update.shelfI18n = toI18n(d.shelf);
  if (Array.isArray(d.components)) {
    const comps = d.components.map((c) => ({
      ...c,
      ...(c.nameI18n || !c.name ? {} : { nameI18n: toI18n(c.name) }),
    }));
    if (JSON.stringify(comps) !== JSON.stringify(d.components)) update.components = comps;
  }
  itemI18n.set(doc.id, update.nameI18n ?? d.nameI18n);
  if (Object.keys(update).length) plan.push({ ref: doc.ref, data: update });
}

// loans
for (const doc of await load('loans')) {
  const d = doc.data();
  if (!d.itemNameI18n && itemI18n.get(d.itemId)) {
    plan.push({ ref: doc.ref, data: { itemNameI18n: itemI18n.get(d.itemId) } });
  }
}

// catalog collections (only needed if they hold plain strings)
for (const doc of await load('categories')) {
  const d = doc.data();
  if (typeof d.name === 'string') plan.push({ ref: doc.ref, data: { name: toI18n(d.name) } });
}
for (const doc of await load('branches')) {
  const d = doc.data();
  const u = {};
  for (const f of ['name', 'hours', 'location']) if (typeof d[f] === 'string') u[f] = toI18n(d[f]);
  if (Object.keys(u).length) plan.push({ ref: doc.ref, data: u });
}
for (const doc of await load('models')) {
  const d = doc.data();
  const u = {};
  for (const f of ['tags', 'boxContents']) {
    if (Array.isArray(d[f]) && d[f].some((x) => typeof x === 'string')) {
      u[f] = d[f].map((x) => (typeof x === 'string' ? toI18n(x) : x));
    }
  }
  if (Object.keys(u).length) plan.push({ ref: doc.ref, data: u });
}

console.log(`${apply ? 'APPLY' : 'DRY RUN'}: ${plan.length} document(s) to update`);
for (const p of plan) console.log(`  ${p.ref.path}: ${Object.keys(p.data).join(', ')}`);
if (unknown.size) {
  console.log('\nNo translation known for these texts (copied into all languages, please edit):');
  for (const t of unknown) console.log(`  - ${t}`);
}

if (!apply) {
  console.log('\nNothing was written. Run with --apply to back up and write.');
  process.exit(0);
}

const dir = `backup/${new Date().toISOString().replace(/[:.]/g, '-')}`;
mkdirSync(dir, { recursive: true });
for (const [name, docs] of Object.entries(backup)) {
  writeFileSync(`${dir}/${name}.json`, JSON.stringify(docs, null, 2));
}
console.log(`\nBackup written to ${dir} (it is git-ignored, it may contain student names)`);

for (let i = 0; i < plan.length; i += 400) {
  const batch = db.batch();
  for (const p of plan.slice(i, i + 400)) batch.update(p.ref, p.data);
  await batch.commit();
}
console.log('Done.');
