// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'LabAI Tracker';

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
  String get aboutApp =>
      'LabAI Tracker · كلية كينيرت الأكاديمية. استعر بمسح رمز QR وأعد بفحص بالصورة.';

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
  String get welcomeTitle => 'مرحبًا بك في LabAI Tracker';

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
}
