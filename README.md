# LabAI Tracker

اسم التطبيق: Grab&Go (الاسم السابق: LabAI Tracker)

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

---

## Sprint 02 status (branch `design_ui`)

Done: **F4** date reservations, **F5** staff handover and return, **F6** auto-cancel and reminders, **F7** pricing, payment and deposit. They replace the Sprint 01 self-borrow / self-return flow (tag `sprint-01` keeps that version). The app has the new teal & sand design and three languages (English, العربية, עברית).

| Feature | What it does | Main files |
|---|---|---|
| F4 | Student books a model for a date range (start today..+14 days, no max length). A free unit is allocated in a Firestore transaction; overlaps are checked per unit. Max 3 open bookings. Personal QR `LABAI-R:<reservationId>` (device stickers stay `LABAI:<code>`). | `domain/reservation_rules.dart`, `data/reservation_repository.dart`, `screens/reserve_screen.dart`, `screens/reservation_confirm_screen.dart` |
| F5 | My shift tab (staff) / Admin > Pickups and returns: pickups, active and overdue loans. Handover = payment recorded, then scan the device sticker (reserved unit, or another free unit of the same model; other models are refused). Return = component checklist, 24 h damage reports, late days, damage charge, deposit refund. | `screens/staff/*`, `screens/scan_flow.dart` |
| F6 | A reserved booking not picked up by 21:00 (Asia/Jerusalem) on its first day is expired on the client (no Cloud Functions, Spark plan); expired bookings never block days. Local reminders (flutter_local_notifications): pickup morning, 09:00 the day before return, return day. Overdue loans are flagged and block new bookings. | `services/reminder_service.dart`, `screens/home_shell.dart` |
| F7 | `dailyPrice` and `deviceValue` on models. Rent = daily price × days; deposit = 20% of device value; Cash or Visa installments (max ceil(days/30), at most 12); late days at the daily price. No payment gateway, no card data is stored. | `domain/pricing_rules.dart`, `models/payment_plan.dart` |

Business rules are pure Dart with unit tests: `test/reservation_rules_test.dart`, `test/pricing_rules_test.dart` (all PRD worked examples).

### One-time data step (admin script)

Models need prices. With the admin key outside the repo (`GOOGLE_APPLICATION_CREDENTIALS`):

```
node scripts/set_prices.mjs            # dry run
node scripts/set_prices.mjs --apply    # writes dailyPrice and deviceValue
```

### Roles and staff login

After choosing the language the app asks **who are you?**
- **Student:** full name + student number (`role = "student"`).
- **Staff:** full name + a 6-digit login code given by an admin. The code is the id of a document in the `staffRoster` collection (`fullName`, `role` = `staff` or `admin`, `active`, `createdAt`, `createdBy`). The profile is created with the role stored in the roster, and the login code is kept in `users/{uid}/private/auth`, which only its owner can read (nobody else, not even an admin or other staff, can read another person's code or profile); a wrong or disabled code shows "login code is not correct". Staff permissions are checked against the roster on every request, so disabling an entry removes the permissions at once.
- **Admin:** the staff permissions, plus an **Admin** tab (with pickups and returns, and no shifts): staff list, add a staff member (random unused 6-digit code, shown once with a Copy button), disable/enable, new code (creates a new entry and disables the old one). An admin cannot disable themselves.
- **Sign out** (Profile tab) returns to the language screen.

**Adding the first admin by hand** (once, in the Firebase console; choose your own code and do not write it in the code or this README):
1. Firebase console > Firestore Database > Start collection > `staffRoster`.
2. Document ID: a 6-digit number you choose (this is your login code).
3. Fields: `fullName` (string), `role` = `admin` (string), `active` = `true` (boolean), `createdAt` (timestamp), `createdBy` = `console` (string).
4. In the app choose **Staff**, enter the same name and the code. You become an admin and can add everybody else from the Admin tab.

Known limit: the 6-digit code space is one million values. The rules reject a wrong code, but Spark has no rate limiting, so keep the codes private and disable members who leave.

### Security rules

`firestore.rules`: a profile can only be created as `student` and nobody can change their own role; reservations and payments are readable only by their student and staff; students create only their own `reserved` booking and can only cancel it; only active staff set `active` / `returned`, record payments and change unit status. The booking calendar (`units/{id}.bookings`) is protected without Cloud Functions using `getAfter` / `existsAfter`: a student can add exactly one entry only together with a new `reserved` reservation of theirs (same unit, start and end date, created in the same transaction), and can remove an entry only when their own reservation becomes `cancelled` or `expired` in the same transaction. Staff can change anything on a unit; any other change by a student is refused. Because students only append, expired entries stay in the array and are ignored when reading (`isBookingLive`); staff may clean them. Rules tests (Firebase Emulator, needs Java): `npm install` then `npm run test:rules` (tests in `test_rules/`).

### Responsibility table

| Area | Owner |
|---|---|
| F4 reservations, F6 expiry/reminders | Mohamed |
| F5 staff screens, F7 pricing | Mohamed |

## Staff hours and pay

- **Shifts:** a staff member (not an admin) starts and ends a shift from the "My shift" tab, and can take breaks. Start and end are the **server time** (`request.time`), never the phone clock. Only one shift can be open at a time (`openShifts/{uid}` marker). Break times are server times too, and break time is not counted as working time. The same tab lists this month's shifts and the total, with no wage or salary.
- **Wage:** the hourly wage (0-1000 ₪) is a field of the `staffRoster` document, which only admins can read, so staff never see it. The admin sets it when adding a person and can change it from the Admin tab.
- **Payroll (admin):** Admin tab > "Hours and payroll": choose the month, see shifts, hours (h:mm), wage and salary per person and the grand total. A shift counts in the month it **started** in (Jerusalem time). Open shifts are not counted until closed. A person with a new login code keeps one row (`memberId`).
- **Corrections:** an admin can close a forgotten shift or correct its times; every correction stores `editedBy`, `editedByName` and `editedAt` (server time) and shows "Corrected by ..." on the shift. Shifts are never deleted.
- **Rules:** see the `shifts` and `openShifts` sections of `firestore.rules`; covered by tests in `test_rules` (79 tests in total).

