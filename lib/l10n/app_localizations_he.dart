// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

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

  @override
  String pricePerDayDeposit(String daily, String deposit) {
    return '$daily ליום · פיקדון $deposit';
  }

  @override
  String get errNoPrice => 'המחיר של המכשיר עדיין לא נקבע. פנו לצוות המעבדה.';

  @override
  String get reserveAction => 'הזמנה';

  @override
  String get overdueBlocksNote =>
      'יש לכם השאלה באיחור. החזירו אותה במשרד; לא ניתן להזמין ציוד חדש עד אז.';

  @override
  String unitCodeLabel(String code) {
    return 'יחידה $code';
  }

  @override
  String overdueDaysNote(int days, String date) {
    return 'באיחור של $days ימים · היה אמור לחזור ב-$date';
  }

  @override
  String returnAtOfficeBy(String date) {
    return 'החזירו למשרד עד $date';
  }

  @override
  String bookingRange(String start, String end, int days) {
    return '$start – $end · $days ימים';
  }

  @override
  String get tapToShowQr => 'הקישו להצגת קוד ה-QR';

  @override
  String lateDaysNote(int days) {
    return '$days ימי איחור';
  }

  @override
  String depositRefundedNote(String amount) {
    return 'פיקדון שהוחזר: $amount';
  }

  @override
  String get cancelBookingTitle => 'לבטל את ההזמנה?';

  @override
  String get cancelBookingBody => 'הימים יתפנו לסטודנטים אחרים.';

  @override
  String get keepBooking => 'להשאיר';

  @override
  String get cancelBookingAction => 'ביטול הזמנה';

  @override
  String get bookingCancelled => 'ההזמנה בוטלה.';

  @override
  String get bookingConfirmedTitle => 'ההזמנה אושרה';

  @override
  String get bookingTitle => 'הזמנה';

  @override
  String get errReservationNotFound => 'ההזמנה לא נמצאה.';

  @override
  String get showQrAtOffice => 'הציגו את קוד ה-QR במשרד המעבדה לקבלת המכשיר.';

  @override
  String get bookingExpiredNote =>
      'ההזמנה פגה: לא נאספה לפני המועד האחרון. הימים התפנו.';

  @override
  String get bookingCancelledNote => 'ההזמנה בוטלה.';

  @override
  String get bookingActiveNote =>
      'המכשיר נמסר לכם. החזירו אותו למשרד עד תאריך ההחזרה.';

  @override
  String get bookingReturnedNote => 'המכשיר הוחזר. תודה!';

  @override
  String get pickupDayTitle => 'יום האיסוף';

  @override
  String get returnDateLabel => 'תאריך החזרה';

  @override
  String get durationTitle => 'משך';

  @override
  String pickupDeadlineNote(int hour) {
    return 'יש לאסוף עד $hour:00 באותו יום, אחרת ההזמנה פגה.';
  }

  @override
  String get paymentTitle => 'תשלום';

  @override
  String payAtOfficeNote(String amount) {
    return 'יש לשלם $amount במשרד לפני המסירה.';
  }

  @override
  String get reserveTitle => 'הזמנת מכשיר';

  @override
  String get fewerDays => 'יום פחות';

  @override
  String get moreDays => 'יום נוסף';

  @override
  String get pickReturnDate => 'בחירת תאריך החזרה';

  @override
  String bookingSummaryDates(String start, String end) {
    return 'מ-$start עד $end';
  }

  @override
  String unitsFreeOnDays(int free, int total) {
    return '$free מתוך $total יחידות פנויות בימים אלה';
  }

  @override
  String get noUnitFreeOnDays => 'אין יחידה פנויה בימים אלה';

  @override
  String get tryOtherDays => 'נסו יום איסוף אחר או פחות ימים.';

  @override
  String get payCash => 'מזומן';

  @override
  String get payVisa => 'ויזה';

  @override
  String get installmentsLabel => 'תשלומים';

  @override
  String installmentsCount(int n) {
    return '$n תשלומים';
  }

  @override
  String installmentsRule(int max) {
    return 'עד $max (אחד לכל 30 ימי השכרה).';
  }

  @override
  String priceRent(String daily, int days) {
    return 'שכירות ($daily × $days ימים)';
  }

  @override
  String get priceDeposit => 'פיקדון (מוחזר)';

  @override
  String get priceDueAtHandover => 'לתשלום במשרד';

  @override
  String priceLaterInstallments(int count) {
    return 'תשלומים נוספים ($count)';
  }

  @override
  String get cashExplain => 'מזומן: כל השכירות והפיקדון במשרד לפני המסירה.';

  @override
  String visaExplain(int count) {
    return 'ויזה ב-$count תשלומים: התשלום הראשון והפיקדון לפני המסירה; הצוות מתעד את השאר. האפליקציה אינה שומרת פרטי כרטיס.';
  }

  @override
  String get confirmBooking => 'אישור הזמנה';

  @override
  String get noCardNote => 'לא מבוצע תשלום באפליקציה. משלמים במשרד המעבדה.';

  @override
  String get rentLabel => 'שכירות';

  @override
  String installmentNumber(int number, int total) {
    return 'תשלום $number מתוך $total';
  }

  @override
  String get depositRefunded => 'פיקדון שהוחזר';

  @override
  String get statusCancelled => 'בוטלה';

  @override
  String get statusExpired => 'פגה';

  @override
  String refundToStudent(String amount) {
    return 'החזר לסטודנט: $amount';
  }

  @override
  String extraOwedNote(String amount) {
    return 'הפיקדון לא מכסה הכול: נותר חוב של $amount.';
  }

  @override
  String returnDueSummary(String date) {
    return 'מועד ההחזרה $date';
  }

  @override
  String get settlementTitle => 'סגירת פיקדון';

  @override
  String get damageChargeLabel => 'חיוב נזק';

  @override
  String get staffNoteLabel => 'הערת צוות (אופציונלי)';

  @override
  String lateFeeLabel(int days, String daily) {
    return 'ימי איחור: $days × $daily';
  }

  @override
  String unpaidRentNote(String amount) {
    return 'נותרו תשלומי שכירות שלא שולמו: $amount. יש לגבות לפני הסגירה.';
  }

  @override
  String get errNotReserved => 'ההזמנה לא ממתינה לאיסוף (כבר טופלה).';

  @override
  String get errNotActive => 'ההזמנה אינה השאלה פעילה.';

  @override
  String get errExpired => 'ההזמנה פגה כי לא נאספה עד 21:00 ביום הראשון.';

  @override
  String get errNoUnitFree => 'אין יחידה פנויה בימים אלה. בחרו ימים אחרים.';

  @override
  String errMaxOpen(int max) {
    return 'יש לכם כבר $max הזמנות או השאלות פתוחות. סיימו אחת לפני הזמנה נוספת.';
  }

  @override
  String get errHasOverdue =>
      'יש לכם השאלה באיחור. החזירו אותה לפני הזמנה חדשה.';

  @override
  String get errStartInPast => 'יום האיסוף לא יכול להיות בעבר.';

  @override
  String errStartTooFar(int days) {
    return 'אפשר להזמין עד $days ימים מראש.';
  }

  @override
  String get errNoDays => 'בחרו לפחות יום אחד.';

  @override
  String get errBadInstallments => 'יותר מדי תשלומים לאורך השכירות הזה.';

  @override
  String get errPaymentNotRecorded =>
      'יש לתעד את התשלום קודם ואז למסור את המכשיר.';

  @override
  String get errWrongModel =>
      'המכשיר מדגם אחר מזה שהוזמן. יש למסור יחידה מהדגם שהוזמן.';

  @override
  String get errUnitBusy => 'היחידה הזו מוזמנת לאחר בימים אלה.';

  @override
  String get errUnitUnavailable =>
      'היחידה מושאלת או בתחזוקה ואי אפשר למסור אותה.';

  @override
  String get errCannotCancel => 'כבר אי אפשר לבטל את ההזמנה.';

  @override
  String get paymentRecorded => 'התשלום תועד.';

  @override
  String get scanDeviceTitle => 'סריקת המכשיר';

  @override
  String scanDeviceHint(String code) {
    return 'סרקו את המדבקה של המכשיר שנמסר (שמור: $code).';
  }

  @override
  String get handoverDone => 'נמסר';

  @override
  String handoverDoneSwapped(String code) {
    return 'הסטודנט קיבל את היחידה $code במקום השמורה. ההזמנה עודכנה.';
  }

  @override
  String handoverDoneBody(String code) {
    return 'היחידה $code מושאלת כעת לסטודנט.';
  }

  @override
  String get handoverTitle => 'מסירת מכשיר';

  @override
  String get studentLabel => 'סטודנט';

  @override
  String get reservedUnitLabel => 'היחידה השמורה';

  @override
  String get step1Payment => '1. תשלום';

  @override
  String get step2Device => '2. מכשיר';

  @override
  String get step2Explain =>
      'סרקו את מדבקת המכשיר. חייב להיות היחידה השמורה או יחידה פנויה מאותו דגם.';

  @override
  String recordPaymentButton(String amount) {
    return 'תיעוד קבלת תשלום ($amount)';
  }

  @override
  String get scanDeviceButton => 'סריקת המכשיר ומסירה';

  @override
  String get scanReservationQr => 'סריקת QR';

  @override
  String tabPickups(int count) {
    return 'איסופים ($count)';
  }

  @override
  String tabActive(int count) {
    return 'פעילות ($count)';
  }

  @override
  String tabOverdue(int count) {
    return 'באיחור ($count)';
  }

  @override
  String get noPickups => 'אין הזמנות הממתינות לאיסוף.';

  @override
  String get noOverdue => 'אין השאלות באיחור.';

  @override
  String get pickupToday => 'איסוף היום';

  @override
  String paymentPending(String amount) {
    return 'התשלום טרם תועד: $amount לתשלום';
  }

  @override
  String recordInstallment(int number, String amount) {
    return 'תיעוד תשלום $number ($amount)';
  }

  @override
  String get notifPickupTitle => 'היום אוספים את המכשיר';

  @override
  String get notifReturnTomorrowTitle => 'ההחזרה מחר';

  @override
  String get notifReturnTodayTitle => 'היום מחזירים את המכשיר';

  @override
  String notifPickupBody(String name, int hour) {
    return '$name: יש לאסוף ממשרד המעבדה עד $hour:00, אחרת ההזמנה פגה.';
  }

  @override
  String notifReturnTomorrowBody(String name) {
    return '$name אמור לחזור מחר.';
  }

  @override
  String notifReturnTodayBody(String name) {
    return '$name אמור לחזור היום. ימי איחור מחויבים.';
  }

  @override
  String get notifChannelName => 'תזכורות להזמנות';

  @override
  String get whoAreYou => 'מי אתם?';

  @override
  String get iAmStudent => 'סטודנט';

  @override
  String get iAmStudentHint => 'השאלת ציוד מעבדה';

  @override
  String get iAmStaff => 'עובד';

  @override
  String get iAmStaffHint => 'כניסה עם קוד מהמנהל';

  @override
  String get staffLoginTitle => 'כניסת צוות';

  @override
  String get staffLoginHint => 'הזינו שם מלא וקוד כניסה בן 6 ספרות.';

  @override
  String get staffCodeLabel => 'קוד כניסה (6 ספרות)';

  @override
  String get staffCodeWrong => 'קוד הכניסה שגוי.';

  @override
  String get staffLoginAction => 'כניסה';

  @override
  String get logoutAction => 'התנתקות';

  @override
  String get logoutTitle => 'להתנתק?';

  @override
  String get logoutBody => 'תחזרו למסך בחירת השפה ותצטרכו להיכנס מחדש.';

  @override
  String get navAdmin => 'ניהול';

  @override
  String get addStaffTitle => 'הוספת איש צוות';

  @override
  String get addStaffAction => 'הוספת איש צוות';

  @override
  String get roleStaff => 'צוות';

  @override
  String get roleAdmin => 'מנהל';

  @override
  String get memberActive => 'פעיל';

  @override
  String get memberDisabled => 'מושבת';

  @override
  String addedOn(String date) {
    return 'נוסף $date';
  }

  @override
  String get newCodeAction => 'קוד חדש';

  @override
  String get newCodeTitle => 'ליצור קוד חדש?';

  @override
  String newCodeBody(String name) {
    return 'הקוד הישן של $name יפסיק לעבוד מיד ויווצר קוד חדש.';
  }

  @override
  String codeForTitle(String name) {
    return 'הקוד של $name';
  }

  @override
  String get codeShownOnce => 'הקוד מוצג פעם אחת בלבד. העתיקו ומסרו אותו לאדם.';

  @override
  String get copyCode => 'העתקה';

  @override
  String get codeCopied => 'הקוד הועתק.';

  @override
  String get cannotDisableSelf => 'אי אפשר להשבית את עצמכם.';

  @override
  String get noStaffYet => 'אין אנשי צוות עדיין.';

  @override
  String get you => 'אתם';

  @override
  String get reserveStudentsOnly => 'ההזמנה זמינה לסטודנטים בלבד';

  @override
  String get iAmAdmin => 'מנהל';

  @override
  String get iAmAdminHint => 'ניהול צוות וקודים';

  @override
  String get adminLoginTitle => 'כניסת מנהל';

  @override
  String get adminLoginHint => 'הזינו שם מלא וקוד מנהל בן 6 ספרות.';

  @override
  String get adminCodeNotAdmin => 'הקוד הזה אינו של מנהל.';

  @override
  String get staffCodeUseAdmin =>
      'הקוד אינו תקף לעובד. אם אתם מנהלים, השתמשו באפשרות מנהל.';

  @override
  String get shiftCardTitle => 'משמרת עבודה';

  @override
  String get startShift => 'תחילת משמרת';

  @override
  String get endShift => 'סיום משמרת';

  @override
  String get shiftNone => 'אין משמרת פתוחה.';

  @override
  String get shiftStarted => 'המשמרת התחילה.';

  @override
  String get shiftEnded => 'המשמרת הסתיימה.';

  @override
  String get endShiftTitle => 'לסיים את המשמרת?';

  @override
  String get endShiftBody => 'זמן הסיום יירשם עכשיו ולא תוכלו לשנות אותו.';

  @override
  String hoursThisMonth(String hours) {
    return 'שעות החודש: $hours';
  }

  @override
  String get noShiftsThisMonth => 'אין עדיין משמרות החודש.';

  @override
  String get shiftInProgress => 'פעילה';

  @override
  String shiftCorrectedBy(String name) {
    return 'תוקנה על ידי $name';
  }

  @override
  String get hourlyWageLabel => 'שכר לשעה (₪)';

  @override
  String get hourlyWageInvalid => 'הזינו שכר בין 0 ל-1000.';

  @override
  String hourlyWageValue(String amount) {
    return '$amount ₪ לשעה';
  }

  @override
  String get hourlyWageNotSet => 'שכר לשעה לא הוגדר';

  @override
  String get editWageAction => 'שכר לשעה';

  @override
  String get wageSaved => 'השכר נשמר.';

  @override
  String get saveAction => 'שמירה';

  @override
  String get hoursAndPayroll => 'שעות ושכר';

  @override
  String get previousMonth => 'החודש הקודם';

  @override
  String get nextMonth => 'החודש הבא';

  @override
  String get colEmployee => 'עובד';

  @override
  String get colShifts => 'משמרות';

  @override
  String get colHours => 'שעות';

  @override
  String get colWage => 'שכר לשעה';

  @override
  String get colSalary => 'שכר';

  @override
  String get payrollTotal => 'סך הכול';

  @override
  String get noShiftsInMonth => 'אין משמרות בחודש הזה.';

  @override
  String openShiftsNote(int count) {
    return '$count משמרות פתוחות לא נספרות עד שיסגרו.';
  }

  @override
  String get closeShiftAction => 'סגירת משמרת';

  @override
  String get editShiftTimes => 'תיקון זמנים';

  @override
  String get shiftStartLabel => 'התחלה';

  @override
  String get shiftEndLabel => 'סיום';

  @override
  String get shiftEndBeforeStart => 'הסיום חייב להיות אחרי ההתחלה ולא בעתיד.';

  @override
  String get shiftCorrected => 'המשמרת עודכנה.';

  @override
  String shiftHours(String hm) {
    return '$hm ש׳';
  }

  @override
  String welcomeTo(String appName) {
    return 'ברוכים הבאים ל-$appName';
  }

  @override
  String aboutApp(String appName) {
    return '$appName · המכללה האקדמית כנרת. משאילים בסריקת QR ומחזירים עם בדיקת תמונה.';
  }

  @override
  String get navMyShift => 'המשמרת שלי';

  @override
  String get takeBreak => 'הפסקה';

  @override
  String get resumeShift => 'חזרה לעבודה';

  @override
  String get statusWorking => 'בעבודה';

  @override
  String get statusOnBreak => 'בהפסקה';

  @override
  String get breakStarted => 'ההפסקה התחילה.';

  @override
  String get breakEnded => 'חזרת לעבודה.';

  @override
  String breakDuration(String hm) {
    return 'הפסקה: $hm';
  }

  @override
  String shiftsCount(int count) {
    return 'מספר משמרות: $count';
  }

  @override
  String get workTasks => 'משימות עבודה';

  @override
  String get myShiftsThisMonth => 'המשמרות שלי החודש';

  @override
  String get pickupsAndReturns => 'איסופים והחזרות';

  @override
  String get removeStaffAction => 'הסרת עובד';

  @override
  String get removeStaffTitle => 'להסיר את העובד?';

  @override
  String removeStaffBody(String name) {
    return 'האם להסיר את $name? לא יוכל להיכנס יותר.';
  }

  @override
  String staffRemoved(String name) {
    return '$name הוסר.';
  }

  @override
  String get accessLostTitle => 'הגישה בוטלה';

  @override
  String get accessLostBody =>
      'הגישה שלך הוסרה או הושבתה על ידי המנהל. תתבצע יציאה מהחשבון.';

  @override
  String get cartTitle => 'סל הזמנות';

  @override
  String cartTooltip(int count) {
    return 'סל הזמנות, $count מכשירים';
  }

  @override
  String get cartAddAction => 'הוסף לסל';

  @override
  String get cartAdded => 'נוסף לסל';

  @override
  String cartFullNote(int max) {
    return 'הסל מכיל עד $max מכשירים.';
  }

  @override
  String get cartEmptyTitle => 'הסל שלך ריק';

  @override
  String get cartEmptyHint =>
      'פתחו דף מכשיר ולחצו \"הוסף לסל\" כדי להזמין כמה מכשירים בבת אחת.';

  @override
  String get cartSameDatesNote => 'יום איסוף אחד ומשך אחד לכל המכשירים.';

  @override
  String cartDevicesHeading(int count) {
    return 'מכשירים ($count)';
  }

  @override
  String get cartAvailable => 'זמין בתאריכים אלה';

  @override
  String get cartUnavailable => 'לא זמין בתאריכים אלה';

  @override
  String get cartRemoveTooltip => 'הסר מהסל';

  @override
  String cartDeviceCost(String rent, String deposit) {
    return 'שכירות $rent · פיקדון $deposit';
  }

  @override
  String get cartNoPrice => 'אין עדיין מחיר למכשיר זה; הסירו אותו כדי להמשיך.';

  @override
  String get cartTotalRent => 'סך השכירות';

  @override
  String get cartTotalDeposit => 'סך הפיקדון (20%)';

  @override
  String get cartGrandTotal => 'סך הכל';

  @override
  String cartConfirmAction(int count) {
    return 'אישור הזמנת $count מכשירים';
  }

  @override
  String get cartBlockedUnavailable =>
      'הסירו את המכשיר באדום או שנו תאריכים כדי להמשיך.';

  @override
  String cartBlockedLimit(int open, int items, int max) {
    return 'יש לך $open הזמנות פתוחות. עם $items מכשירים בסל תעברו את המגבלה של $max. הסירו מכשירים או סיימו הזמנה קודם.';
  }

  @override
  String get groupBookingTitle => 'הזמנה קבוצתית';

  @override
  String get groupBookingConfirmed => 'ההזמנה אושרה';

  @override
  String groupDevicesCount(int count) {
    return '$count מכשירים';
  }

  @override
  String groupBadge(int count) {
    return 'הזמנה קבוצתית · $count מכשירים';
  }

  @override
  String get groupQrNote => 'קוד QR אחד לכל המכשירים. הציגו אותו במשרד.';

  @override
  String get groupTotalLabel => 'סך כל המכשירים';

  @override
  String get groupPaymentsHeading => 'תשלום לכל המכשירים';

  @override
  String get groupHandoverTitle => 'מסירה קבוצתית';

  @override
  String get groupNotFound => 'לא נמצאו הזמנות לקוד הקבוצה הזה.';

  @override
  String groupRecordPayment(String amount) {
    return 'רישום תשלום לכל המכשירים ($amount)';
  }

  @override
  String get groupScanStep => 'סרקו את המדבקה של כל מכשיר';

  @override
  String get groupScanStepExplain =>
      'סרקו מכשיר אחד בכל פעם. כשכולם נסרקו, מסרו את כולם יחד.';

  @override
  String get groupScanDevice => 'סרוק';

  @override
  String groupScannedUnit(String unit) {
    return 'נסרק: $unit';
  }

  @override
  String groupHandOverAll(int count) {
    return 'מסירת כל $count המכשירים';
  }

  @override
  String get groupHandoverDone => 'כל המכשירים נמסרו';

  @override
  String groupHandoverDoneBody(int count) {
    return '$count מכשירים נמסרו יחד.';
  }

  @override
  String get errTooManyInGroup => 'הסל מכיל בין מכשיר אחד ל-3 מכשירים.';

  @override
  String get errDuplicateUnit =>
      'אותו מכשיר נסרק פעמיים. סרקו כל מכשיר פעם אחת.';

  @override
  String get groupReturnTitle => 'החזרה קבוצתית';

  @override
  String get groupReturnHint => 'קבלו כל מכשיר בנפרד: לחצו על מכשיר.';

  @override
  String get favTooltipAdd => 'הוסף למועדפים';

  @override
  String get favTooltipRemove => 'הסר מהמועדפים';

  @override
  String get favoritesTitle => 'מועדפים';

  @override
  String get favoritesEmpty => 'אין עדיין מועדפים';

  @override
  String get favoritesEmptyHint => 'לחצו על הלב במכשיר כדי לשמור אותו כאן.';

  @override
  String favoritesCount(int count, int max) {
    return '$count מתוך $max מועדפים';
  }

  @override
  String favAvailableNow(int free, int total) {
    return '$free מתוך $total זמינים כעת';
  }

  @override
  String get favNotifySwitch => 'עדכנו אותי כשיהיה זמין';

  @override
  String get favNotifyNote => 'נשלח לך התראה כשיהיה זמין.';

  @override
  String favLimitReached(int max) {
    return 'אפשר לשמור עד $max מועדפים. הסירו אחד קודם.';
  }

  @override
  String favAvailableBanner(String model) {
    return '$model זמין כעת';
  }

  @override
  String get notifAvailableTitle => 'זמין כעת';

  @override
  String notifAvailableBody(String model) {
    return '$model זמין כעת. לחצו כדי לפתוח.';
  }

  @override
  String get notifPermTitle => 'ההתראות כבויות';

  @override
  String get notifPermBody =>
      'כדי לקבל התראה כשמכשיר מתפנה, אפשרו התראות לאפליקציה בהגדרות הטלפון. גם בלי זה יופיע סרגל במסך הבית כשתפתחו את האפליקציה.';

  @override
  String get notifOpenSettings => 'פתיחת הגדרות';

  @override
  String get chatWithStaff => 'צ\'אט עם הצוות';

  @override
  String get chatEmpty => 'אין עדיין הודעות.';

  @override
  String get chatHint => 'כתבו הודעה…';

  @override
  String chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get chatSend => 'שליחה';

  @override
  String get chatAttachBooking => 'צירוף הזמנה';

  @override
  String get chatAttachedBooking => 'הזמנה מצורפת';

  @override
  String get chatRemoveAttachment => 'הסרת הצירוף';

  @override
  String get chatPickBooking => 'בחרו הזמנה';

  @override
  String get chatNoBookings => 'אין לכם הזמנות עדיין.';

  @override
  String chatBookingChip(String model, String range) {
    return 'הזמנה: $model · $range';
  }

  @override
  String get chatBookingLoading => 'הזמנה…';

  @override
  String get chatEmptyError => 'כתבו הודעה קודם.';

  @override
  String chatTooLong(int max) {
    return 'הודעה יכולה להכיל עד $max תווים.';
  }

  @override
  String chatTooltip(int count) {
    return 'צ\'אט עם הצוות, $count שלא נקראו';
  }

  @override
  String get chatInboxTitle => 'תיבת הודעות';

  @override
  String chatInboxUnread(int count) {
    return '$count שלא נקראו';
  }

  @override
  String get chatInboxEmpty => 'אין כאן שיחות.';

  @override
  String chatFilterOpen(int count) {
    return 'פתוחות ($count)';
  }

  @override
  String chatFilterResolved(int count) {
    return 'טופלו ($count)';
  }

  @override
  String get chatMarkResolved => 'טופל';

  @override
  String get chatReopen => 'פתיחה מחדש';

  @override
  String get chatResolvedNote =>
      'סומנה כמטופלת. הודעה חדשה מהסטודנט תפתח אותה מחדש.';

  @override
  String chatStudentInfo(String name) {
    return 'סטודנט: $name';
  }

  @override
  String chatOpenBookings(int count) {
    return '$count הזמנות פתוחות';
  }

  @override
  String chatNotifTitleStaff(String name) {
    return 'הודעה חדשה מ-$name';
  }

  @override
  String get chatNotifTitleStudent => 'תגובה חדשה מהצוות';
}
