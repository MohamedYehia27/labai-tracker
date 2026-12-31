// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get close => 'إغلاق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get continueAction => 'متابعة';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get back => 'رجوع';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get errPermission => 'تم رفض الإذن. تحقّق من قواعد أمان Firestore.';

  @override
  String get errNetwork =>
      'لا يوجد اتصال بالخادم. تحقّق من الإنترنت وحاول مرة أخرى.';

  @override
  String get errGeneric => 'حدث خطأ ما. حاول مرة أخرى بعد قليل.';

  @override
  String get errItemNotFound => 'لم يتم العثور على هذا الصنف في النظام.';

  @override
  String get errItemOnLoan => 'هذا الصنف مُعار حاليًا.';

  @override
  String get errLoanNotFound => 'لم يتم العثور على الإعارة.';

  @override
  String get errLoanReturned => 'تمت إعادة هذه الإعارة بالفعل.';

  @override
  String get errReportWindowClosed =>
      'انتهت مهلة الإبلاغ البالغة 24 ساعة. يُرجى التواصل مع موظفي المختبر.';

  @override
  String get errAlreadyReported =>
      'تم إرسال بلاغ عن هذا المكوّن لهذه الإعارة مسبقًا.';

  @override
  String errNotAvailable(String status) {
    return 'هذا الصنف غير متاح حاليًا. حالته: $status.';
  }

  @override
  String get errNeedsApproval =>
      'هذا الصنف يحتاج إلى موافقة الموظفين. الاستعارة بموافقة الموظفين ستُضاف في المرحلة القادمة، وحتى ذلك الحين يُرجى التوجّه إلى موظف المختبر.';

  @override
  String errMaxLoans(int max) {
    return 'وصلت إلى الحد الأقصى وهو $max إعارات نشطة. أعد صنفًا قبل استعارة صنف جديد.';
  }

  @override
  String get statusAvailable => 'متاح';

  @override
  String get statusBorrowed => 'مُعار';

  @override
  String get statusInReview => 'قيد المراجعة';

  @override
  String get statusBroken => 'معطّل';

  @override
  String get loanActive => 'نشطة';

  @override
  String get loanInReview => 'قيد مراجعة الموظفين';

  @override
  String get loanReturned => 'أُعيدت';

  @override
  String get loanReserved => 'محجوزة';

  @override
  String get catalogEmpty =>
      'الكتالوج فارغ. تملؤه نسخ التطوير بمعدات تجريبية عند أول تشغيل.';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء النور';

  @override
  String hiUser(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get searchHintLoading => 'ابحث عن معدات: حواسيب، Pi، حساسات…';

  @override
  String searchHint(int count) {
    return 'ابحث في $count صنفًا: حواسيب، Pi، حساسات…';
  }

  @override
  String get noNotifications => 'لا توجد إشعارات جديدة.';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get categoriesTitle => 'الفئات';

  @override
  String get laptopsAvailable => 'حواسيب محمولة متاحة';

  @override
  String seeAll(String models) {
    return 'عرض كل $models';
  }

  @override
  String get kitsBoards => 'الأطقم واللوحات';

  @override
  String get statAvailableNow => 'متاح الآن';

  @override
  String get statLabBranches => 'فروع المختبر';

  @override
  String get statYourLoans => 'إعاراتك';

  @override
  String modelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نموذج',
      many: '$count نموذجًا',
      few: '$count نماذج',
      two: 'نموذجان',
      one: 'نموذج واحد',
      zero: 'لا نماذج',
    );
    return '$_temp0';
  }

  @override
  String unitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة',
      many: '$count وحدة',
      few: '$count وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
      zero: 'لا وحدات',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'أقل من يوم',
    );
    return '$_temp0';
  }

  @override
  String hoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: 'أقل من ساعة',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: 'أقل من دقيقة',
    );
    return '$_temp0';
  }

  @override
  String freeNowCount(int count) {
    return '$count متاح الآن';
  }

  @override
  String get catalogTitle => 'الكتالوج';

  @override
  String get loadingTitle => 'جارٍ التحميل…';

  @override
  String get searchByHint => 'ابحث بالاسم أو المواصفات أو الوسم';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterFreeNow => 'المتاح الآن';

  @override
  String get filterMacos => 'macOS';

  @override
  String get filterWindows => 'Windows';

  @override
  String get filterLinux => 'Linux';

  @override
  String get noMatches => 'لا توجد نماذج تطابق بحثك أو عوامل التصفية.';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String freeOf(int free, int total) {
    return '$free من $total متاح';
  }

  @override
  String ofTotalFree(int total) {
    return 'من $total متاح';
  }

  @override
  String get chooseConfig => 'اختر التكوين';

  @override
  String get pickupTitle => 'مكان الاستلام';

  @override
  String branchFree(int count) {
    return '$count متاح';
  }

  @override
  String get noUnitsConfig => 'لا توجد وحدات من هذا التكوين بعد.';

  @override
  String get inTheBox => 'داخل العلبة · يفحصها الذكاء الاصطناعي عند الإرجاع';

  @override
  String get similarModels => 'نماذج مشابهة';

  @override
  String loanPeriod(String duration) {
    return 'مدة الإعارة $duration';
  }

  @override
  String get scanToBorrow => 'امسح رمز QR للاستعارة';

  @override
  String get scanQr => 'مسح رمز QR';

  @override
  String get modelNotFound => 'لم يتم العثور على النموذج.';

  @override
  String get defaultConfigName => 'قياسي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCatalog => 'الكتالوج';

  @override
  String get navMyLoans => 'إعاراتي';

  @override
  String get navProfile => 'حسابي';

  @override
  String get statActive => 'نشطة';

  @override
  String get statReadyPickup => 'جاهزة للاستلام';

  @override
  String get statReturnedOnTime => 'أُعيدت في الموعد';

  @override
  String activeLoansHeading(int count) {
    return 'الإعارات النشطة ($count)';
  }

  @override
  String reservedHeading(int count) {
    return 'المحجوزة ($count)';
  }

  @override
  String historyHeading(int count) {
    return 'السجل ($count)';
  }

  @override
  String get noActiveLoans => 'لا توجد إعارات نشطة.';

  @override
  String get noLoansYet =>
      'لا توجد إعارات بعد. ابدأ من الكتالوج أو امسح رمز صنف.';

  @override
  String get overdue => 'متأخرة';

  @override
  String get dueToday => 'تستحق اليوم';

  @override
  String timeLeft(String duration) {
    return 'متبقٍّ $duration';
  }

  @override
  String inTime(String duration) {
    return 'بعد $duration';
  }

  @override
  String overdueBy(String duration) {
    return 'متأخرة $duration';
  }

  @override
  String returnBy(String date, String remaining) {
    return 'الإرجاع قبل $date، $remaining';
  }

  @override
  String get startAiReturn => 'بدء فحص الإرجاع بالذكاء الاصطناعي';

  @override
  String get returnItem => 'إرجاع الصنف';

  @override
  String get reportDamageAction => 'الإبلاغ عن ضرر موجود';

  @override
  String get reportWindowClosedNote =>
      'انتهت مهلة الـ24 ساعة للإبلاغ عن الضرر الموجود.';

  @override
  String pickUpAt(String branch) {
    return 'الاستلام من $branch';
  }

  @override
  String heldUntil(String date) {
    return 'محجوزة حتى $date';
  }

  @override
  String borrowedOn(String date) {
    return 'تمت الاستعارة $date';
  }

  @override
  String returnedOn(String date) {
    return 'أُعيد $date';
  }

  @override
  String missingList(String list) {
    return 'ناقص: $list';
  }

  @override
  String codeLabel(String code) {
    return 'الرمز $code';
  }

  @override
  String studentNo(String no) {
    return 'رقم الطالب $no';
  }

  @override
  String get yourActivity => 'نشاطك';

  @override
  String get returnedStat => 'أُعيدت';

  @override
  String get languageRow => 'اللغة';

  @override
  String get chooseLanguage => 'اختر لغتك';

  @override
  String get aiReturnTitle => 'فحص الإرجاع بالذكاء الاصطناعي';

  @override
  String borrowedDue(String borrowed, String due) {
    return 'تمت الاستعارة $borrowed · الاستحقاق $due';
  }

  @override
  String get overdueNote => 'متأخرة';

  @override
  String get manualCheckBadge => 'فحص يدوي · الكشف بالصور قريبًا';

  @override
  String get scoreAllSet => 'كل شيء جاهز';

  @override
  String get scoreAlmost => 'أوشكت على الانتهاء';

  @override
  String get scoreMissing => 'هناك أصناف ناقصة';

  @override
  String get tickEach => 'ضع علامة على كل مكوّن تُعيده.';

  @override
  String get allConfirmed => 'تم تأكيد كل المكوّنات.';

  @override
  String get boxOk => 'سليم';

  @override
  String get boxNeedsCheck => 'يحتاج فحصًا';

  @override
  String get boxMissing => 'ناقص';

  @override
  String tapToChange(String name, String state) {
    return '$name، $state. المس للتغيير.';
  }

  @override
  String get graceInfo =>
      'أي ضرر أبلغت عنه كضرر موجود خلال مهلة الـ24 ساعة لن يُحتسب عليك.';

  @override
  String get resetChecks => 'إعادة تعيين العلامات';

  @override
  String get confirmReturn => 'تأكيد الإرجاع';

  @override
  String get reportAndReturn => 'أبلغ وأعد';

  @override
  String get returnComplete => 'اكتمل الإرجاع';

  @override
  String get sentToReview => 'أُرسل لمراجعة الموظفين';

  @override
  String get returnCompleteBody =>
      'تم تأكيد جميع المكوّنات. أُغلقت الإعارة وأصبح الصنف متاحًا من جديد.';

  @override
  String notConfirmed(String list) {
    return 'مكوّنات لم تُؤكَّد: $list.';
  }

  @override
  String get allReportedNote =>
      'تم الإبلاغ عنها جميعًا كضرر موجود، لذلك لن تُحتسب عليك.';

  @override
  String get staffWillDecide => 'سيفحص أحد الموظفين الصنف ويقرر.';

  @override
  String get confirmLoanTitle => 'تأكيد الإعارة';

  @override
  String returnByLabel(String date) {
    return 'الإرجاع قبل: $date';
  }

  @override
  String get checkIncludes => 'قبل التأكيد، تأكد أن الصنف يتضمن:';

  @override
  String get loanRecorded => 'تم تسجيل الإعارة';

  @override
  String loanRecordedBody(String name, String code, String due) {
    return '$name، الرمز $code.\nالإرجاع قبل $due.\nوجدت مكوّنًا ناقصًا أو تالفًا؟ يمكنك الإبلاغ عنه في «إعاراتي» خلال 24 ساعة من الآن.';
  }

  @override
  String canReportUntil(String date) {
    return 'يمكنك الإبلاغ حتى $date.';
  }

  @override
  String get componentLabel => 'المكوّن';

  @override
  String get chooseComponent => 'اختر مكوّنًا';

  @override
  String get whatFound => 'ماذا وجدت؟';

  @override
  String get whatFoundHint => 'مثال: حساس واحد ناقص، الكابل ممزق';

  @override
  String get describeProblem => 'صِف المشكلة بخمسة أحرف على الأقل';

  @override
  String get sendReport => 'إرسال البلاغ';

  @override
  String get reportSaved =>
      'تم حفظ البلاغ. لن يُحتسب هذا المكوّن عليك عند الإرجاع.';

  @override
  String get itemNotFound => 'لم يتم العثور على الصنف.';

  @override
  String get scanCodeTitle => 'مسح الرمز';

  @override
  String get enterCodeTitle => 'إدخال رمز الصنف';

  @override
  String get itemCodeLabel => 'رمز الصنف';

  @override
  String get itemCodeHint => 'مثال: A-03';

  @override
  String get pointCamera => 'وجّه الكاميرا نحو الرمز على الصنف';

  @override
  String get enterManually => 'إدخال الرمز يدويًا';

  @override
  String codeNotRecognised(String code) {
    return 'الرمز $code غير معروف.';
  }

  @override
  String get fillDetails => 'قبل أول إعارة، أدخل بياناتك.';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get enterFullName => 'أدخل اسمك الكامل';

  @override
  String get studentNumber => 'رقم الطالب';

  @override
  String get studentNoInvalid => 'رقم الطالب من 6 إلى 9 أرقام';

  @override
  String get saveContinue => 'حفظ ومتابعة';

  @override
  String get moreActivity => 'الإعارات النشطة';

  @override
  String pricePerDayDeposit(String daily, String deposit) {
    return '$daily لكل يوم · تأمين $deposit';
  }

  @override
  String get errNoPrice => 'لم يُحدَّد سعر هذا الجهاز بعد. اسأل موظف المختبر.';

  @override
  String get reserveAction => 'احجز';

  @override
  String get overdueBlocksNote =>
      'لديك استعارة متأخرة. أعدها إلى المكتب؛ لا يمكنك حجز أجهزة جديدة قبل ذلك.';

  @override
  String unitCodeLabel(String code) {
    return 'الوحدة $code';
  }

  @override
  String overdueDaysNote(int days, String date) {
    return 'متأخر $days يوم · موعد الإرجاع $date';
  }

  @override
  String returnAtOfficeBy(String date) {
    return 'أعد الجهاز إلى المكتب حتى $date';
  }

  @override
  String bookingRange(String start, String end, int days) {
    return '$start – $end · $days يوم';
  }

  @override
  String get tapToShowQr => 'اضغط لعرض رمز QR';

  @override
  String lateDaysNote(int days) {
    return '$days أيام تأخير';
  }

  @override
  String depositRefundedNote(String amount) {
    return 'التأمين المُسترد: $amount';
  }

  @override
  String get cancelBookingTitle => 'إلغاء هذا الحجز؟';

  @override
  String get cancelBookingBody => 'ستصبح الأيام متاحة لطلاب آخرين.';

  @override
  String get keepBooking => 'الإبقاء عليه';

  @override
  String get cancelBookingAction => 'إلغاء الحجز';

  @override
  String get bookingCancelled => 'تم إلغاء الحجز.';

  @override
  String get bookingConfirmedTitle => 'تم تأكيد الحجز';

  @override
  String get bookingTitle => 'الحجز';

  @override
  String get errReservationNotFound => 'لم يتم العثور على الحجز.';

  @override
  String get showQrAtOffice =>
      'اعرض رمز QR هذا في مكتب المختبر لاستلام الجهاز.';

  @override
  String get bookingExpiredNote =>
      'انتهى هذا الحجز لأنه لم يُستلم قبل الموعد النهائي. الأيام متاحة من جديد.';

  @override
  String get bookingCancelledNote => 'تم إلغاء هذا الحجز.';

  @override
  String get bookingActiveNote =>
      'تم تسليمك الجهاز. أعده إلى المكتب حتى تاريخ الإرجاع.';

  @override
  String get bookingReturnedNote => 'تم إرجاع الجهاز. شكرًا لك!';

  @override
  String get pickupDayTitle => 'يوم الاستلام';

  @override
  String get returnDateLabel => 'تاريخ الإرجاع';

  @override
  String get durationTitle => 'المدة';

  @override
  String pickupDeadlineNote(int hour) {
    return 'استلمه حتى الساعة $hour:00 من ذلك اليوم وإلا ينتهي الحجز.';
  }

  @override
  String get paymentTitle => 'الدفع';

  @override
  String payAtOfficeNote(String amount) {
    return 'ادفع $amount في المكتب قبل التسليم.';
  }

  @override
  String get reserveTitle => 'حجز جهاز';

  @override
  String get fewerDays => 'يوم أقل';

  @override
  String get moreDays => 'يوم أكثر';

  @override
  String get pickReturnDate => 'اختر تاريخ الإرجاع';

  @override
  String bookingSummaryDates(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String unitsFreeOnDays(int free, int total) {
    return '$free من $total وحدات متاحة في هذه الأيام';
  }

  @override
  String get noUnitFreeOnDays => 'لا توجد وحدة متاحة في هذه الأيام';

  @override
  String get tryOtherDays => 'جرّب يوم استلام آخر أو عددًا أقل من الأيام.';

  @override
  String get payCash => 'نقدًا';

  @override
  String get payVisa => 'فيزا';

  @override
  String get installmentsLabel => 'الدفعات';

  @override
  String installmentsCount(int n) {
    return '$n دفعات';
  }

  @override
  String installmentsRule(int max) {
    return 'حتى $max (دفعة لكل 30 يومًا من الإيجار).';
  }

  @override
  String priceRent(String daily, int days) {
    return 'الإيجار ($daily × $days يوم)';
  }

  @override
  String get priceDeposit => 'التأمين (قابل للاسترداد)';

  @override
  String get priceDueAtHandover => 'المطلوب دفعه في المكتب';

  @override
  String priceLaterInstallments(int count) {
    return 'الدفعات اللاحقة ($count)';
  }

  @override
  String get cashExplain =>
      'نقدًا: كامل الإيجار مع التأمين في المكتب قبل التسليم.';

  @override
  String visaExplain(int count) {
    return 'فيزا على $count دفعات: الدفعة الأولى والتأمين قبل التسليم، ويسجّل الموظف الباقي. التطبيق لا يحفظ بيانات البطاقة أبدًا.';
  }

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get noCardNote => 'لا يتم أي دفع داخل التطبيق. الدفع في مكتب المختبر.';

  @override
  String get rentLabel => 'الإيجار';

  @override
  String installmentNumber(int number, int total) {
    return 'الدفعة $number من $total';
  }

  @override
  String get depositRefunded => 'التأمين المُسترد';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusExpired => 'منتهي';

  @override
  String refundToStudent(String amount) {
    return 'المبلغ المُسترد للطالب: $amount';
  }

  @override
  String extraOwedNote(String amount) {
    return 'التأمين لا يغطي كل شيء: متبقٍ $amount.';
  }

  @override
  String returnDueSummary(String date) {
    return 'موعد الإرجاع $date';
  }

  @override
  String get settlementTitle => 'تسوية التأمين';

  @override
  String get damageChargeLabel => 'رسوم الضرر';

  @override
  String get staffNoteLabel => 'ملاحظة الموظف (اختياري)';

  @override
  String lateFeeLabel(int days, String daily) {
    return 'أيام التأخير: $days × $daily';
  }

  @override
  String unpaidRentNote(String amount) {
    return 'ما زالت هناك دفعات إيجار غير مسددة: $amount. حصّلها قبل الإغلاق.';
  }

  @override
  String get errNotReserved => 'هذا الحجز ليس بانتظار الاستلام (تمت معالجته).';

  @override
  String get errNotActive => 'هذا الحجز ليس استعارة نشطة.';

  @override
  String get errExpired =>
      'انتهى هذا الحجز لأنه لم يُستلم قبل الساعة 21:00 من يومه الأول.';

  @override
  String get errNoUnitFree =>
      'لا توجد وحدة متاحة في هذه الأيام. اختر أيامًا أخرى.';

  @override
  String errMaxOpen(int max) {
    return 'لديك بالفعل $max حجوزات أو استعارات مفتوحة. أنهِ واحدًا قبل حجز آخر.';
  }

  @override
  String get errHasOverdue => 'لديك استعارة متأخرة. أعدها قبل الحجز من جديد.';

  @override
  String get errStartInPast => 'لا يمكن أن يكون يوم الاستلام في الماضي.';

  @override
  String errStartTooFar(int days) {
    return 'يمكنك الحجز قبل $days يومًا كحد أقصى.';
  }

  @override
  String get errNoDays => 'اختر يومًا واحدًا على الأقل.';

  @override
  String get errBadInstallments => 'عدد الدفعات أكبر من المسموح لهذه المدة.';

  @override
  String get errPaymentNotRecorded => 'سجّل الدفع أولًا ثم سلّم الجهاز.';

  @override
  String get errWrongModel =>
      'هذا الجهاز من موديل مختلف عن المحجوز. سلّم وحدة من الموديل المحجوز.';

  @override
  String get errUnitBusy => 'هذه الوحدة محجوزة لشخص آخر في تلك الأيام.';

  @override
  String get errUnitUnavailable =>
      'هذه الوحدة مُعارة أو في الصيانة ولا يمكن تسليمها.';

  @override
  String get errCannotCancel => 'لم يعد بالإمكان إلغاء هذا الحجز.';

  @override
  String get paymentRecorded => 'تم تسجيل الدفع.';

  @override
  String get scanDeviceTitle => 'امسح الجهاز';

  @override
  String scanDeviceHint(String code) {
    return 'امسح ملصق الجهاز الذي تسلّمه (المحجوز: $code).';
  }

  @override
  String get handoverDone => 'تم التسليم';

  @override
  String handoverDoneSwapped(String code) {
    return 'استلم الطالب الوحدة $code بدل المحجوزة. تم تحديث الحجز.';
  }

  @override
  String handoverDoneBody(String code) {
    return 'الوحدة $code أصبحت معارة للطالب.';
  }

  @override
  String get handoverTitle => 'تسليم جهاز';

  @override
  String get studentLabel => 'الطالب';

  @override
  String get reservedUnitLabel => 'الوحدة المحجوزة';

  @override
  String get step1Payment => '١. الدفع';

  @override
  String get step2Device => '٢. الجهاز';

  @override
  String get step2Explain =>
      'امسح ملصق الجهاز. يجب أن يكون الوحدة المحجوزة أو وحدة حرة من الموديل نفسه.';

  @override
  String recordPaymentButton(String amount) {
    return 'تسجيل استلام الدفع ($amount)';
  }

  @override
  String get scanDeviceButton => 'امسح الجهاز وسلّم';

  @override
  String get scanReservationQr => 'مسح QR';

  @override
  String tabPickups(int count) {
    return 'الاستلام ($count)';
  }

  @override
  String tabActive(int count) {
    return 'نشطة ($count)';
  }

  @override
  String tabOverdue(int count) {
    return 'متأخرة ($count)';
  }

  @override
  String get noPickups => 'لا توجد حجوزات بانتظار الاستلام.';

  @override
  String get noOverdue => 'لا توجد استعارات متأخرة.';

  @override
  String get pickupToday => 'استلام اليوم';

  @override
  String paymentPending(String amount) {
    return 'لم يُسجَّل الدفع بعد: المطلوب $amount';
  }

  @override
  String recordInstallment(int number, String amount) {
    return 'تسجيل الدفعة $number ($amount)';
  }

  @override
  String get notifPickupTitle => 'استلم جهازك اليوم';

  @override
  String get notifReturnTomorrowTitle => 'موعد الإرجاع غدًا';

  @override
  String get notifReturnTodayTitle => 'أعد جهازك اليوم';

  @override
  String notifPickupBody(String name, int hour) {
    return '$name: استلمه من مكتب المختبر حتى الساعة $hour:00 وإلا ينتهي الحجز.';
  }

  @override
  String notifReturnTomorrowBody(String name) {
    return 'موعد إرجاع $name غدًا.';
  }

  @override
  String notifReturnTodayBody(String name) {
    return 'موعد إرجاع $name اليوم. تُحتسب أيام التأخير.';
  }

  @override
  String get notifChannelName => 'تذكيرات الحجز';

  @override
  String get whoAreYou => 'من أنت؟';

  @override
  String get iAmStudent => 'طالب';

  @override
  String get iAmStudentHint => 'استعارة معدات المختبر';

  @override
  String get iAmStaff => 'موظف';

  @override
  String get iAmStaffHint => 'الدخول برمز من المدير';

  @override
  String get staffLoginTitle => 'دخول الموظفين';

  @override
  String get staffLoginHint =>
      'أدخل اسمك الكامل ورمز الدخول المكوّن من 6 أرقام.';

  @override
  String get staffCodeLabel => 'رمز الدخول (6 أرقام)';

  @override
  String get staffCodeWrong => 'رمز الدخول غير صحيح.';

  @override
  String get staffLoginAction => 'تسجيل الدخول';

  @override
  String get logoutAction => 'تسجيل الخروج';

  @override
  String get logoutTitle => 'تسجيل الخروج؟';

  @override
  String get logoutBody => 'ستعود إلى شاشة اختيار اللغة وتسجّل الدخول من جديد.';

  @override
  String get navAdmin => 'إدارة';

  @override
  String get addStaffTitle => 'إضافة موظف';

  @override
  String get addStaffAction => 'إضافة موظف';

  @override
  String get roleStaff => 'موظف';

  @override
  String get roleAdmin => 'مدير';

  @override
  String get memberActive => 'فعّال';

  @override
  String get memberDisabled => 'معطّل';

  @override
  String addedOn(String date) {
    return 'أُضيف $date';
  }

  @override
  String get newCodeAction => 'رمز جديد';

  @override
  String get newCodeTitle => 'توليد رمز جديد؟';

  @override
  String newCodeBody(String name) {
    return 'سيتوقف رمز $name القديم فورًا ويُنشأ رمز جديد.';
  }

  @override
  String codeForTitle(String name) {
    return 'رمز $name';
  }

  @override
  String get codeShownOnce =>
      'يُعرض هذا الرمز مرة واحدة فقط. انسخه وسلّمه للشخص.';

  @override
  String get copyCode => 'نسخ';

  @override
  String get codeCopied => 'تم نسخ الرمز.';

  @override
  String get cannotDisableSelf => 'لا يمكنك تعطيل نفسك.';

  @override
  String get noStaffYet => 'لا يوجد موظفون بعد.';

  @override
  String get you => 'أنت';

  @override
  String get reserveStudentsOnly => 'الحجز متاح للطلاب فقط';

  @override
  String get iAmAdmin => 'مدير';

  @override
  String get iAmAdminHint => 'إدارة الموظفين والرموز';

  @override
  String get adminLoginTitle => 'دخول المدير';

  @override
  String get adminLoginHint =>
      'أدخل اسمك الكامل ورمز دخول المدير المكوّن من 6 أرقام.';

  @override
  String get adminCodeNotAdmin => 'هذا الرمز ليس لمدير.';

  @override
  String get staffCodeUseAdmin =>
      'هذا الرمز غير صالح لموظف. إذا كنت مديرًا فاستخدم خيار المدير.';

  @override
  String get shiftCardTitle => 'وردية العمل';

  @override
  String get startShift => 'بدء الوردية';

  @override
  String get endShift => 'إنهاء الوردية';

  @override
  String get shiftNone => 'لا توجد وردية مفتوحة.';

  @override
  String get shiftStarted => 'بدأت الوردية.';

  @override
  String get shiftEnded => 'انتهت الوردية.';

  @override
  String get endShiftTitle => 'إنهاء الوردية؟';

  @override
  String get endShiftBody => 'يُسجَّل وقت الانتهاء الآن ولا يمكنك تعديله.';

  @override
  String hoursThisMonth(String hours) {
    return 'ساعات هذا الشهر: $hours';
  }

  @override
  String get noShiftsThisMonth => 'لا توجد ورديات هذا الشهر بعد.';

  @override
  String get shiftInProgress => 'جارية';

  @override
  String shiftCorrectedBy(String name) {
    return 'صُحِّحت بواسطة $name';
  }

  @override
  String get hourlyWageLabel => 'أجر الساعة (₪)';

  @override
  String get hourlyWageInvalid => 'أدخل أجرًا بين 0 و1000.';

  @override
  String hourlyWageValue(String amount) {
    return '$amount ₪ للساعة';
  }

  @override
  String get hourlyWageNotSet => 'أجر الساعة غير محدد';

  @override
  String get editWageAction => 'أجر الساعة';

  @override
  String get wageSaved => 'تم حفظ الأجر.';

  @override
  String get saveAction => 'حفظ';

  @override
  String get hoursAndPayroll => 'الساعات والرواتب';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get colEmployee => 'الموظف';

  @override
  String get colShifts => 'الورديات';

  @override
  String get colHours => 'الساعات';

  @override
  String get colWage => 'أجر الساعة';

  @override
  String get colSalary => 'الراتب';

  @override
  String get payrollTotal => 'المجموع';

  @override
  String get noShiftsInMonth => 'لا توجد ورديات في هذا الشهر.';

  @override
  String openShiftsNote(int count) {
    return '$count وردية مفتوحة لا تُحسب قبل إغلاقها.';
  }

  @override
  String get closeShiftAction => 'إغلاق الوردية';

  @override
  String get editShiftTimes => 'تصحيح الوقت';

  @override
  String get shiftStartLabel => 'البداية';

  @override
  String get shiftEndLabel => 'النهاية';

  @override
  String get shiftEndBeforeStart =>
      'يجب أن تكون النهاية بعد البداية وليست في المستقبل.';

  @override
  String get shiftCorrected => 'تم تحديث الوردية.';

  @override
  String shiftHours(String hm) {
    return '$hm س';
  }

  @override
  String welcomeTo(String appName) {
    return 'مرحبًا بك في $appName';
  }

  @override
  String aboutApp(String appName) {
    return '$appName · كلية كينيرت الأكاديمية. استعر بمسح رمز QR وأعد بفحص بالصورة.';
  }

  @override
  String get navMyShift => 'ورديتي';

  @override
  String get takeBreak => 'استراحة';

  @override
  String get resumeShift => 'استئناف';

  @override
  String get statusWorking => 'في العمل';

  @override
  String get statusOnBreak => 'في استراحة';

  @override
  String get breakStarted => 'بدأت الاستراحة.';

  @override
  String get breakEnded => 'استأنفت العمل.';

  @override
  String breakDuration(String hm) {
    return 'استراحة: $hm';
  }

  @override
  String shiftsCount(int count) {
    return 'عدد الورديات: $count';
  }

  @override
  String get workTasks => 'مهام العمل';

  @override
  String get myShiftsThisMonth => 'وردياتي هذا الشهر';

  @override
  String get pickupsAndReturns => 'الاستلام والإرجاع';

  @override
  String get removeStaffAction => 'إزالة الموظف';

  @override
  String get removeStaffTitle => 'إزالة الموظف؟';

  @override
  String removeStaffBody(String name) {
    return 'هل تريد إزالة $name؟ لن يستطيع الدخول بعد الآن';
  }

  @override
  String staffRemoved(String name) {
    return 'تمت إزالة $name.';
  }

  @override
  String get accessLostTitle => 'تم إلغاء الدخول';

  @override
  String get accessLostBody =>
      'أُزيل دخولك أو عُطّل من قبل المدير. سيتم تسجيل خروجك.';

  @override
  String get cartTitle => 'سلة الحجز';

  @override
  String cartTooltip(int count) {
    return 'سلة الحجز، $count أجهزة';
  }

  @override
  String get cartAddAction => 'أضف للسلة';

  @override
  String get cartAdded => 'تمت الإضافة إلى السلة';

  @override
  String cartFullNote(int max) {
    return 'تتسع السلة لـ $max أجهزة كحد أقصى.';
  }

  @override
  String get cartEmptyTitle => 'سلتك فارغة';

  @override
  String get cartEmptyHint =>
      'افتح صفحة جهاز واضغط «أضف للسلة» لتحجز عدة أجهزة دفعة واحدة.';

  @override
  String get cartSameDatesNote => 'يوم استلام واحد ومدة واحدة لكل الأجهزة.';

  @override
  String cartDevicesHeading(int count) {
    return 'الأجهزة ($count)';
  }

  @override
  String get cartAvailable => 'متاح في هذه التواريخ';

  @override
  String get cartUnavailable => 'غير متاح في هذه التواريخ';

  @override
  String get cartRemoveTooltip => 'إزالة من السلة';

  @override
  String cartDeviceCost(String rent, String deposit) {
    return 'الإيجار $rent · التأمين $deposit';
  }

  @override
  String get cartNoPrice => 'لا يوجد سعر لهذا الجهاز بعد؛ أزله للمتابعة.';

  @override
  String get cartTotalRent => 'مجموع الإيجار';

  @override
  String get cartTotalDeposit => 'مجموع التأمين (20%)';

  @override
  String get cartGrandTotal => 'الإجمالي الكلي';

  @override
  String cartConfirmAction(int count) {
    return 'تأكيد حجز $count أجهزة';
  }

  @override
  String get cartBlockedUnavailable =>
      'أزل الجهاز المعلَّم بالأحمر أو غيّر التواريخ للمتابعة.';

  @override
  String cartBlockedLimit(int open, int items, int max) {
    return 'لديك $open حجوزات مفتوحة. مع $items أجهزة في السلة ستتجاوز الحد الأقصى $max. أزل أجهزة أو أنهِ حجزًا أولًا.';
  }

  @override
  String get groupBookingTitle => 'حجز جماعي';

  @override
  String get groupBookingConfirmed => 'تم تأكيد الحجز';

  @override
  String groupDevicesCount(int count) {
    return '$count أجهزة';
  }

  @override
  String groupBadge(int count) {
    return 'حجز جماعي · $count أجهزة';
  }

  @override
  String get groupQrNote => 'رمز QR واحد لكل الأجهزة. اعرضه في المكتب.';

  @override
  String get groupTotalLabel => 'مجموع كل الأجهزة';

  @override
  String get groupPaymentsHeading => 'دفع كل الأجهزة';

  @override
  String get groupHandoverTitle => 'تسليم جماعي';

  @override
  String get groupNotFound => 'لا توجد حجوزات لرمز المجموعة هذا.';

  @override
  String groupRecordPayment(String amount) {
    return 'تسجيل دفع كل الأجهزة ($amount)';
  }

  @override
  String get groupScanStep => 'امسح ملصق كل جهاز';

  @override
  String get groupScanStepExplain =>
      'امسح جهازًا جهازًا. عند مسح الكل سلّمها معًا.';

  @override
  String get groupScanDevice => 'مسح';

  @override
  String groupScannedUnit(String unit) {
    return 'تم مسح: $unit';
  }

  @override
  String groupHandOverAll(int count) {
    return 'تسليم كل الأجهزة ($count)';
  }

  @override
  String get groupHandoverDone => 'تم تسليم كل الأجهزة';

  @override
  String groupHandoverDoneBody(int count) {
    return 'تم تسليم $count أجهزة معًا.';
  }

  @override
  String get errTooManyInGroup => 'تحتوي السلة على جهاز واحد إلى 3 أجهزة.';

  @override
  String get errDuplicateUnit =>
      'تم مسح الجهاز نفسه مرتين. امسح كل جهاز مرة واحدة.';

  @override
  String get groupReturnTitle => 'إرجاع جماعي';

  @override
  String get groupReturnHint => 'استلم كل جهاز على حدة: اضغط على الجهاز.';

  @override
  String get favTooltipAdd => 'أضف إلى المفضلة';

  @override
  String get favTooltipRemove => 'أزل من المفضلة';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get favoritesEmpty => 'لا توجد مفضلة بعد';

  @override
  String get favoritesEmptyHint => 'اضغط على القلب في أي جهاز ليظهر هنا.';

  @override
  String favoritesCount(int count, int max) {
    return '$count من $max مفضلة';
  }

  @override
  String favAvailableNow(int free, int total) {
    return '$free من $total متاحة الآن';
  }

  @override
  String get favNotifySwitch => 'أعلمني عندما يتوفّر';

  @override
  String get favNotifyNote => 'سنرسل لك إشعارًا عندما يتوفّر.';

  @override
  String favLimitReached(int max) {
    return 'يمكنك حفظ $max موديلًا في المفضلة كحد أقصى. أزل واحدًا أولًا.';
  }

  @override
  String favAvailableBanner(String model) {
    return '$model متاح الآن';
  }

  @override
  String get notifAvailableTitle => 'متاح الآن';

  @override
  String notifAvailableBody(String model) {
    return '$model متاح الآن. اضغط لفتحه.';
  }

  @override
  String get notifPermTitle => 'الإشعارات متوقفة';

  @override
  String get notifPermBody =>
      'لتصلك إشعارات عند توفّر جهاز، اسمح بالإشعارات لهذا التطبيق من إعدادات الهاتف. وبدونها سيظهر لك شريط في الشاشة الرئيسية عند فتح التطبيق.';

  @override
  String get notifOpenSettings => 'فتح الإعدادات';

  @override
  String get chatWithStaff => 'دردشة مع الطاقم';

  @override
  String get chatEmpty => 'لا توجد رسائل بعد.';

  @override
  String get chatHint => 'اكتب رسالة…';

  @override
  String chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatAttachBooking => 'إرفاق حجز';

  @override
  String get chatAttachedBooking => 'تم إرفاق حجز';

  @override
  String get chatRemoveAttachment => 'إزالة المرفق';

  @override
  String get chatPickBooking => 'اختر حجزًا';

  @override
  String get chatNoBookings => 'ليس لديك حجوزات بعد.';

  @override
  String chatBookingChip(String model, String range) {
    return 'حجز: $model · $range';
  }

  @override
  String get chatBookingLoading => 'حجز…';

  @override
  String get chatEmptyError => 'اكتب رسالة أولًا.';

  @override
  String chatTooLong(int max) {
    return 'يمكن أن تصل الرسالة إلى $max حرف.';
  }

  @override
  String chatTooltip(int count) {
    return 'دردشة مع الطاقم، $count غير مقروءة';
  }

  @override
  String get chatInboxTitle => 'صندوق الرسائل';

  @override
  String chatInboxUnread(int count) {
    return '$count غير مقروءة';
  }

  @override
  String get chatInboxEmpty => 'لا توجد محادثات هنا.';

  @override
  String chatFilterOpen(int count) {
    return 'مفتوحة ($count)';
  }

  @override
  String chatFilterResolved(int count) {
    return 'تمت معالجتها ($count)';
  }

  @override
  String get chatMarkResolved => 'تمت المعالجة';

  @override
  String get chatReopen => 'إعادة فتح';

  @override
  String get chatResolvedNote =>
      'تمت معالجتها. رسالة جديدة من الطالب تعيد فتحها.';

  @override
  String chatStudentInfo(String name) {
    return 'الطالب: $name';
  }

  @override
  String chatOpenBookings(int count) {
    return '$count حجوزات مفتوحة';
  }

  @override
  String chatNotifTitleStaff(String name) {
    return 'رسالة جديدة من $name';
  }

  @override
  String get chatNotifTitleStudent => 'رد جديد من الطاقم';
}
