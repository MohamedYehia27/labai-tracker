// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'LabAI Tracker';

  @override
  String get close => 'סגירה';

  @override
  String get cancel => 'ביטול';

  @override
  String get continueAction => 'המשך';

  @override
  String get tryAgain => 'נסו שוב';

  @override
  String get back => 'חזרה';

  @override
  String get clearSearch => 'ניקוי חיפוש';

  @override
  String get errPermission =>
      'אין הרשאה לפעולה הזו. בדקו את כללי האבטחה של Firestore.';

  @override
  String get errNetwork => 'אין חיבור לשרת. בדקו את החיבור לאינטרנט ונסו שוב.';

  @override
  String get errGeneric => 'משהו השתבש. נסו שוב בעוד רגע.';

  @override
  String get errItemNotFound => 'הפריט לא נמצא במערכת.';

  @override
  String get errItemOnLoan => 'הפריט מושאל כרגע.';

  @override
  String get errLoanNotFound => 'ההשאלה לא נמצאה.';

  @override
  String get errLoanReturned => 'ההשאלה הזו כבר הוחזרה.';

  @override
  String get errReportWindowClosed =>
      'חלון הדיווח של 24 שעות נסגר. יש לפנות לאיש הצוות במעבדה.';

  @override
  String get errAlreadyReported => 'כבר נשלח דיווח על רכיב זה בהשאלה הנוכחית.';

  @override
  String errNotAvailable(String status) {
    return 'הפריט אינו זמין כרגע. הסטטוס שלו: $status.';
  }

  @override
  String get errNeedsApproval =>
      'פריט זה דורש אישור צוות. השאלה באישור צוות תתווסף בספרינט הבא, בינתיים פנו לאיש הצוות במעבדה.';

  @override
  String errMaxLoans(int max) {
    return 'הגעת למספר ההשאלות הפעילות המרבי, $max. יש להחזיר פריט לפני השאלה חדשה.';
  }

  @override
  String get statusAvailable => 'זמין';

  @override
  String get statusBorrowed => 'מושאל';

  @override
  String get statusInReview => 'בבדיקה';

  @override
  String get statusBroken => 'לא תקין';

  @override
  String get loanActive => 'פעילה';

  @override
  String get loanInReview => 'בבדיקת צוות';

  @override
  String get loanReturned => 'הוחזרה';

  @override
  String get loanReserved => 'שמורה';

  @override
  String get catalogEmpty =>
      'הקטלוג ריק. בגרסאות פיתוח הוא מתמלא בציוד לדוגמה בהרצה הראשונה.';

  @override
  String get greetingMorning => 'בוקר טוב';

  @override
  String get greetingAfternoon => 'צהריים טובים';

  @override
  String get greetingEvening => 'ערב טוב';

  @override
  String hiUser(String name) {
    return 'היי, $name';
  }

  @override
  String get searchHintLoading => 'חיפוש ציוד: מחשבים, Pi, חיישנים…';

  @override
  String searchHint(int count) {
    return 'חיפוש בין $count פריטים: מחשבים, Pi, חיישנים…';
  }

  @override
  String get noNotifications => 'אין התראות חדשות.';

  @override
  String get notifications => 'התראות';

  @override
  String get categoriesTitle => 'קטגוריות';

  @override
  String get laptopsAvailable => 'מחשבים ניידים זמינים';

  @override
  String seeAll(String models) {
    return 'הצגת כל $models';
  }

  @override
  String get kitsBoards => 'ערכות ולוחות';

  @override
  String get statAvailableNow => 'זמין עכשיו';

  @override
  String get statLabBranches => 'סניפי מעבדה';

  @override
  String get statYourLoans => 'ההשאלות שלך';

  @override
  String modelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דגמים',
      two: 'שני דגמים',
      one: 'דגם אחד',
    );
    return '$_temp0';
  }

  @override
  String unitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count יחידות',
      two: 'שתי יחידות',
      one: 'יחידה אחת',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ימים',
      two: 'יומיים',
      one: 'יום אחד',
    );
    return '$_temp0';
  }

  @override
  String hoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שעות',
      two: 'שעתיים',
      one: 'שעה אחת',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דקות',
      two: 'שתי דקות',
      one: 'דקה אחת',
    );
    return '$_temp0';
  }

  @override
  String freeNowCount(int count) {
    return '$count זמינים עכשיו';
  }

  @override
  String get catalogTitle => 'קטלוג';

  @override
  String get loadingTitle => 'טוען…';

  @override
  String get searchByHint => 'חיפוש לפי שם, מפרט או תגית';

  @override
  String get filterAll => 'הכל';

  @override
  String get filterFreeNow => 'זמין עכשיו';

  @override
  String get filterMacos => 'macOS';

  @override
  String get filterWindows => 'Windows';

  @override
  String get filterLinux => 'Linux';

  @override
  String get noMatches => 'אין דגמים התואמים לחיפוש או למסננים.';

  @override
  String get clearFilters => 'ניקוי מסננים';

  @override
  String freeOf(int free, int total) {
    return '$free מתוך $total זמינים';
  }

  @override
  String ofTotalFree(int total) {
    return 'מתוך $total זמינים';
  }

  @override
  String get chooseConfig => 'בחירת תצורה';

  @override
  String get pickupTitle => 'איפה לאסוף';

  @override
  String branchFree(int count) {
    return '$count זמינים';
  }

  @override
  String get noUnitsConfig => 'אין עדיין יחידות מהתצורה הזו.';

  @override
  String get inTheBox => 'בתוך הקופסה · נבדק על ידי AI בהחזרה';

  @override
  String get similarModels => 'דגמים דומים';

  @override
  String loanPeriod(String duration) {
    return 'משך ההשאלה: $duration';
  }

  @override
  String get scanToBorrow => 'סריקת QR להשאלה';

  @override
  String get scanQr => 'סריקת קוד QR';

  @override
  String get modelNotFound => 'הדגם לא נמצא.';

  @override
  String get defaultConfigName => 'רגיל';

  @override
  String get navHome => 'בית';

  @override
  String get navCatalog => 'קטלוג';

  @override
  String get navMyLoans => 'ההשאלות שלי';

  @override
  String get navProfile => 'פרופיל';

  @override
  String get statActive => 'פעילות';

  @override
  String get statReadyPickup => 'מוכנות לאיסוף';

  @override
  String get statReturnedOnTime => 'הוחזרו בזמן';

  @override
  String activeLoansHeading(int count) {
    return 'השאלות פעילות ($count)';
  }

  @override
  String reservedHeading(int count) {
    return 'שמורות ($count)';
  }

  @override
  String historyHeading(int count) {
    return 'היסטוריה ($count)';
  }

  @override
  String get noActiveLoans => 'אין השאלות פעילות.';

  @override
  String get noLoansYet =>
      'עדיין אין השאלות. אפשר להתחיל מהקטלוג או מסריקת קוד.';

  @override
  String get overdue => 'באיחור';

  @override
  String get dueToday => 'להחזרה היום';

  @override
  String timeLeft(String duration) {
    return 'נותרו $duration';
  }

  @override
  String inTime(String duration) {
    return 'בעוד $duration';
  }

  @override
  String overdueBy(String duration) {
    return 'באיחור של $duration';
  }

  @override
  String returnBy(String date, String remaining) {
    return 'החזרה עד $date, $remaining';
  }

  @override
  String get startAiReturn => 'התחלת בדיקת החזרה עם AI';

  @override
  String get returnItem => 'החזרת פריט';

  @override
  String get reportDamageAction => 'דיווח על נזק קיים';

  @override
  String get reportWindowClosedNote =>
      'חלון הדיווח על נזק קיים, 24 שעות, נסגר.';

  @override
  String pickUpAt(String branch) {
    return 'איסוף ב-$branch';
  }

  @override
  String heldUntil(String date) {
    return 'שמורה עד $date';
  }

  @override
  String borrowedOn(String date) {
    return 'הושאל $date';
  }

  @override
  String returnedOn(String date) {
    return 'הוחזר $date';
  }

  @override
  String missingList(String list) {
    return 'חסר: $list';
  }

  @override
  String codeLabel(String code) {
    return 'קוד $code';
  }

  @override
  String studentNo(String no) {
    return 'מס׳ סטודנט $no';
  }

  @override
  String get yourActivity => 'הפעילות שלך';

  @override
  String get returnedStat => 'הוחזרו';

  @override
  String get aboutApp =>
      'LabAI Tracker · המכללה האקדמית כנרת. משאילים בסריקת QR ומחזירים עם בדיקת תמונה.';

  @override
  String get languageRow => 'שפה';

  @override
  String get chooseLanguage => 'בחרו שפה';

  @override
  String get aiReturnTitle => 'בדיקת החזרה עם AI';

  @override
  String borrowedDue(String borrowed, String due) {
    return 'הושאל $borrowed · להחזרה עד $due';
  }

  @override
  String get overdueNote => 'באיחור';

  @override
  String get manualCheckBadge => 'בדיקה ידנית · זיהוי מתמונה בקרוב';

  @override
  String get scoreAllSet => 'הכול מוכן';

  @override
  String get scoreAlmost => 'כמעט שם';

  @override
  String get scoreMissing => 'חסרים פריטים';

  @override
  String get tickEach => 'סמנו כל רכיב שאתם מחזירים.';

  @override
  String get allConfirmed => 'כל הרכיבים אושרו.';

  @override
  String get boxOk => 'תקין';

  @override
  String get boxNeedsCheck => 'דורש בדיקה';

  @override
  String get boxMissing => 'חסר';

  @override
  String tapToChange(String name, String state) {
    return '$name, $state. הקישו לשינוי.';
  }

  @override
  String get graceInfo =>
      'כל נזק שדווח כנזק קיים בתוך חלון 24 השעות לא ייזקף לחובתך.';

  @override
  String get resetChecks => 'איפוס סימונים';

  @override
  String get confirmReturn => 'אישור החזרה';

  @override
  String get reportAndReturn => 'דיווח והחזרה';

  @override
  String get returnComplete => 'ההחזרה הושלמה';

  @override
  String get sentToReview => 'ההחזרה הועברה לבדיקת צוות';

  @override
  String get returnCompleteBody =>
      'כל הרכיבים אושרו. ההשאלה נסגרה והפריט זמין שוב.';

  @override
  String notConfirmed(String list) {
    return 'רכיבים שלא אושרו: $list.';
  }

  @override
  String get allReportedNote => 'כולם דווחו מראש כנזק קיים, ולא ייזקפו לחובתך.';

  @override
  String get staffWillDecide => 'איש צוות יבדוק את הפריט ויחליט.';

  @override
  String get confirmLoanTitle => 'אישור השאלה';

  @override
  String returnByLabel(String date) {
    return 'מועד ההחזרה: $date';
  }

  @override
  String get checkIncludes => 'לפני האישור, ודאו שהפריט כולל את הרכיבים:';

  @override
  String get loanRecorded => 'ההשאלה נרשמה';

  @override
  String loanRecordedBody(String name, String code, String due) {
    return '$name, קוד $code.\nהחזרה עד $due.\nמצאתם רכיב חסר או פגום? אפשר לדווח עליו במסך ההשאלות שלי, עד 24 שעות מעכשיו.';
  }

  @override
  String canReportUntil(String date) {
    return 'אפשר לדווח עד $date.';
  }

  @override
  String get componentLabel => 'רכיב';

  @override
  String get chooseComponent => 'יש לבחור רכיב';

  @override
  String get whatFound => 'מה מצאתם?';

  @override
  String get whatFoundHint => 'לדוגמה: חסר חיישן אחד, הכבל קרוע';

  @override
  String get describeProblem => 'יש לתאר את הבעיה, לפחות 5 תווים';

  @override
  String get sendReport => 'שליחת דיווח';

  @override
  String get reportSaved => 'הדיווח נשמר. הרכיב לא ייזקף לחובתך בהחזרה.';

  @override
  String get itemNotFound => 'הפריט לא נמצא.';

  @override
  String get scanCodeTitle => 'סריקת קוד';

  @override
  String get enterCodeTitle => 'הקלדת קוד פריט';

  @override
  String get itemCodeLabel => 'קוד הפריט';

  @override
  String get itemCodeHint => 'לדוגמה A-03';

  @override
  String get pointCamera => 'כוונו את המצלמה לקוד שעל הפריט';

  @override
  String get enterManually => 'הקלדת קוד ידנית';

  @override
  String codeNotRecognised(String code) {
    return 'הקוד $code לא מזוהה במערכת.';
  }

  @override
  String get welcomeTitle => 'ברוכים הבאים ל-LabAI Tracker';

  @override
  String get fillDetails => 'לפני ההשאלה הראשונה, מלאו את הפרטים שלכם.';

  @override
  String get fullName => 'שם מלא';

  @override
  String get enterFullName => 'יש להזין שם מלא';

  @override
  String get studentNumber => 'מספר סטודנט';

  @override
  String get studentNoInvalid => 'מספר סטודנט הוא 6 עד 9 ספרות';

  @override
  String get saveContinue => 'שמירה והמשך';

  @override
  String get moreActivity => 'השאלות פעילות';
}
