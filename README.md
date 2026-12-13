# LabAI Tracker

אפליקציית מובייל לניהול השאלה והחזרה של ציוד מעבדה במכללה האקדמית כנרת: ערכות אלקטרוניקה, חיישנים, מחשבים ניידים ותחנות עבודה. נכתבה ב-Flutter ובשפת Dart, עם Firebase Authentication ו-Cloud Firestore.

- **קורס:** פיתוח אפליקציות מובייל חכמות עם AI, תשפ״ז סמסטר א׳
- **מגיש:** מוחמד יחיא אבו אחמד, פרויקט יחיד
- **שלב:** Sprint 01, אפיון ומימוש פיצ'רים

## הפיצ'רים בספרינט הזה

| פיצ'ר | דרישות | מסכים | מסמך אפיון |
| --- | --- | --- | --- |
| F1 · קטלוג ציוד ופרטי פריט | FR-3, FR-4 | S-3, S-4 | `docs/prd/F1-catalog.pdf` |
| F2 · השאלה בסריקת קוד | FR-5, FR-6 | S-5, S-6 | `docs/prd/F2-qr-borrow.pdf` |
| F3 · ההשאלות שלי, החזרה ודיווח נזק | FR-8, FR-13 | S-9, S-7, S-10 | `docs/prd/F3-my-loans-return.pdf` |

המזהים FR ו-S לקוחים ממסמך ה-PRD הכללי של הפרויקט.

## איך מריצים

### דרישות

- Flutter SDK, גרסה יציבה עדכנית
- אמולטור Android או טלפון Android. בלי מצלמה, אפשר להקליד את קוד הפריט ידנית.

### הרצה

```bash
git clone <כתובת המאגר>
cd labai_tracker
flutter pub get
flutter run
```

המאגר כולל את קובצי ההגדרה של Firebase, כך שהאפליקציה מתחברת לפרויקט ה-Firebase של הפרויקט בלי הגדרה נוספת. בהרצה הראשונה האפליקציה מתחברת אוטומטית, מבקשת שם ומספר סטודנט, וממלאת את המלאי בשישה פריטי הדגמה.

### בדיקות

```bash
flutter analyze
flutter test
```

הבדיקות מכסות את כללי ההשאלה וההחזרה (`test/loan_rules_test.dart`) ואת רכיב הסטטוס (`test/widget_test.dart`).

### קודי QR להדגמה

הקודים נמצאים בתיקייה `docs/qr`. אפשר להדפיס את `all_codes.png` או לפתוח קוד על מסך אחר ולסרוק אותו. כל קוד מכיל טקסט בפורמט `LABAI:A-03`.

| קוד | פריט | הערה |
| --- | --- | --- |
| A-01 | ערכת ארדואינו בסיסית | |
| A-03 | ערכת ארדואינו עם חיישנים | |
| H-11 | ערכת חיישנים | |
| R-02 | ערכת רספברי פיי | |
| L-07 | מחשב נייד | דורש אישור צוות, יתווסף בספרינט הבא |
| W-01 | תחנת עבודה | דורש אישור צוות, יתווסף בספרינט הבא |

## מבנה הקוד

```
lib/
  main.dart                 אתחול Firebase, עברית מימין לשמאל
  app/                      ניתוב התחברות, ערכת עיצוב, שירותים
  models/                   Item, Loan, AppUser, סטטוסים
  domain/loan_rules.dart    כללי ההשאלה וההחזרה, ללא Firebase
  data/                     גישה ל-Firestore: פריטים, השאלות, דיווחי נזק
  screens/                  המסכים S-2 עד S-10
  widgets/                  רכיבים משותפים
test/                       בדיקות יחידה ורכיבים
firestore.rules             כללי האבטחה של Firestore
docs/                       קודי QR ומסמכי PRD
scripts/bootstrap.*         הקמה ראשונית של פרויקט Firebase חדש
```

## מודל הנתונים ב-Firestore

| אוסף | שדות עיקריים |
| --- | --- |
| `items` | code, name, category, status, shelf, needsApproval, components, currentLoanId |
| `loans` | itemId, itemCode, userId, status, borrowedAt, dueAt, returnedAt, missingComponents, chargedComponents |
| `damageReports` | loanId, itemId, userId, componentName, description, kind, reportedAt |
| `users` | fullName, studentNo, role |

השאלה והחזרה נכתבות בטרנזקציה, כך ששני סטודנטים לא יכולים לשאול את אותו פריט באותו רגע.

## אבטחה

- אין במאגר סיסמאות, מפתחות שרת או חשבונות שירות.
- הקבצים `lib/firebase_options.dart` ו-`android/app/google-services.json` מכילים מזהי לקוח של Firebase. לפי התיעוד של Firebase אלה מזהים ציבוריים ולא סודות; ההגנה על הנתונים נעשית בכללי האבטחה שבקובץ `firestore.rules`.
- כל משתמש קורא וכותב רק את ההשאלות ואת הדיווחים שלו, ופריטים מתעדכנים רק בשדות הסטטוס.

## הקמה מחדש של פרויקט Firebase

נדרש רק כדי לחבר את הקוד לפרויקט Firebase אחר:

1. ב-[Firebase Console](https://console.firebase.google.com/) יוצרים פרויקט.
2. ב-Authentication מפעילים את ספק ההתחברות Anonymous.
3. ב-Firestore Database יוצרים מסד נתונים.
4. מריצים מתיקיית המאגר: `bash scripts/bootstrap.sh`, או ב-Windows: `powershell -ExecutionPolicy Bypass -File scripts/bootstrap.ps1`.

## מה מתוכנן לספרינטים הבאים

### ספרינט 02 · באפיון

ההשאלה העצמית מוחלפת בהזמנה מראש ובמסירה במשרד על ידי הצוות. מסמכי האפיון נמצאים בתיקייה `docs/prd/sprint-02`.

| פיצ'ר | תיאור | מסמך אפיון | אחראי |
|---|---|---|---|
| F4 | הזמנת ציוד מראש לפי תאריכים, עם קוד QR להזמנה | `docs/prd/sprint-02/F4-date-reservations.pdf` | מוחמד יחיא אבו אחמד |
| F5 | מסירה והחזרה במשרד על ידי הצוות | `docs/prd/sprint-02/F5-staff-handover-return.pdf` | מוחמד יחיא אבו אחמד |
| F6 | ביטול אוטומטי של הזמנה שלא נאספה ותזכורות החזרה | `docs/prd/sprint-02/F6-auto-cancel-reminders.pdf` | מוחמד יחיא אבו אחמד |
| F7 | תמחור יומי, תשלום באשראי בתשלומים או במזומן, ופיקדון | `docs/prd/sprint-02/F7-pricing-payment-deposit.pdf` | מוחמד יחיא אבו אחמד |

### בהמשך

התחברות עם חשבון המכללה (FR-1), אישור צוות למחשבים כבדים (FR-7), בדיקת החזרה מתמונה עם מודל YOLO במקום רשימת הסימון (FR-9 עד FR-11), ותור בדיקה לצוות (FR-12).

---

## English overview


Mobile app for borrowing and returning college lab equipment: electronics kits, sensors, laptops and workstations. Students borrow with a **QR scan**. On return they take **one photo**, and an object-detection model checks that every component is there and the device is undamaged.

**Course:** Smart Mobile Apps with AI, Kinneret Academic College (solo project)
**Status:** Product Requirements Document v1.2 complete; development in progress (Flutter)

## The problem
- Long lines at the lab desk; students find out only at the desk that an item is taken
- Staff count dozens of small components by hand on every return, so items go missing
- No reliable record of who took what, or in what condition

## Key features
- Real-time catalog and availability (status updates in under 5 seconds)
- QR borrowing in **≤15 seconds**; heavy equipment needs staff approval
- **AI return check:** a YOLO model compares the kit photo with its component list (found / missing / uncertain); for laptops it checks that the screen is on and looks for visible damage
- Flagged returns go to a single staff review queue. The model never blames a student on its own
- 24-hour window to report damage that was already there, reminders, and automatic blocking of overdue students

## Architecture
| Layer | Technology |
|---|---|
| Mobile app | **Flutter / Dart** (Android first, iOS later) |
| Auth, DB, storage, push | Firebase Auth, Cloud Firestore (transactions prevent double lending), Cloud Storage, FCM |
| AI inspection service | **Python, FastAPI, YOLO (Ultralytics)** |

## PRD contents
20 functional requirements (MoSCoW-prioritized), 18 measurable non-functional requirements (performance, security, privacy, WCAG 2.1 AA accessibility, offline mode), 8 user stories with Given/When/Then acceptance criteria, 14 screens with wireframes, a data model, a risk analysis and milestones.

📄 [Read the full PRD (Hebrew)](docs/LabAI_Tracker_PRD_v1.2.pdf)
