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

התחברות עם חשבון המכללה (FR-1), אישור צוות למחשבים כבדים (FR-7), בדיקת החזרה מתמונה עם מודל YOLO במקום רשימת הסימון (FR-9 עד FR-11), ותור בדיקה לצוות (FR-12).
