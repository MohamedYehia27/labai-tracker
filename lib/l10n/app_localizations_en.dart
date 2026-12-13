// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LabAI Tracker';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueAction => 'Continue';

  @override
  String get tryAgain => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get errPermission =>
      'Permission denied. Check the Firestore security rules.';

  @override
  String get errNetwork =>
      'No connection to the server. Check your internet and try again.';

  @override
  String get errGeneric =>
      'Something went wrong. Please try again in a moment.';

  @override
  String get errItemNotFound => 'This item was not found in the system.';

  @override
  String get errItemOnLoan => 'This item is on loan right now.';

  @override
  String get errLoanNotFound => 'Loan not found.';

  @override
  String get errLoanReturned => 'This loan was already returned.';

  @override
  String get errReportWindowClosed =>
      'The 24-hour reporting window has closed. Please contact the lab staff.';

  @override
  String get errAlreadyReported =>
      'A report for this component was already sent for this loan.';

  @override
  String errNotAvailable(String status) {
    return 'This item is not available right now. Its status: $status.';
  }

  @override
  String get errNeedsApproval =>
      'This item needs staff approval. Borrowing with approval arrives in the next sprint, for now please ask the lab staff.';

  @override
  String errMaxLoans(int max) {
    return 'You reached the maximum of $max active loans. Return an item before borrowing a new one.';
  }

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusBorrowed => 'Borrowed';

  @override
  String get statusInReview => 'In review';

  @override
  String get statusBroken => 'Broken';

  @override
  String get loanActive => 'Active';

  @override
  String get loanInReview => 'In staff review';

  @override
  String get loanReturned => 'Returned';

  @override
  String get loanReserved => 'Reserved';

  @override
  String get catalogEmpty =>
      'The catalog is empty. Debug builds fill it with sample equipment on the first run.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String hiUser(String name) {
    return 'Hi, $name';
  }

  @override
  String get searchHintLoading => 'Search items: laptops, Pi, sensors…';

  @override
  String searchHint(int count) {
    return 'Search $count items: laptops, Pi, sensors…';
  }

  @override
  String get noNotifications => 'No new notifications.';

  @override
  String get notifications => 'Notifications';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get laptopsAvailable => 'Laptops available';

  @override
  String seeAll(String models) {
    return 'See all $models';
  }

  @override
  String get kitsBoards => 'Kits & boards';

  @override
  String get statAvailableNow => 'Available now';

  @override
  String get statLabBranches => 'Lab branches';

  @override
  String get statYourLoans => 'Your loans';

  @override
  String modelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String unitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String hoursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String freeNowCount(int count) {
    return '$count free now';
  }

  @override
  String get catalogTitle => 'Catalog';

  @override
  String get loadingTitle => 'Loading…';

  @override
  String get searchByHint => 'Search by name, spec or tag';

  @override
  String get filterAll => 'All';

  @override
  String get filterFreeNow => 'Free now';

  @override
  String get filterMacos => 'macOS';

  @override
  String get filterWindows => 'Windows';

  @override
  String get filterLinux => 'Linux';

  @override
  String get noMatches => 'No models match your search or filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String freeOf(int free, int total) {
    return '$free of $total free';
  }

  @override
  String ofTotalFree(int total) {
    return 'of $total free';
  }

  @override
  String get chooseConfig => 'Choose configuration';

  @override
  String get pickupTitle => 'Where to pick it up';

  @override
  String branchFree(int count) {
    return '$count free';
  }

  @override
  String get noUnitsConfig => 'No units of this configuration yet.';

  @override
  String get inTheBox => 'In the box · checked by AI on return';

  @override
  String get similarModels => 'Similar models';

  @override
  String loanPeriod(String duration) {
    return 'Loan period $duration';
  }

  @override
  String get scanToBorrow => 'Scan QR to borrow';

  @override
  String get scanQr => 'Scan QR code';

  @override
  String get modelNotFound => 'Model not found.';

  @override
  String get defaultConfigName => 'Standard';

  @override
  String get navHome => 'Home';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navMyLoans => 'My loans';

  @override
  String get navProfile => 'Profile';

  @override
  String get statActive => 'Active';

  @override
  String get statReadyPickup => 'Ready to pick up';

  @override
  String get statReturnedOnTime => 'Returned on time';

  @override
  String activeLoansHeading(int count) {
    return 'Active loans ($count)';
  }

  @override
  String reservedHeading(int count) {
    return 'Reserved ($count)';
  }

  @override
  String historyHeading(int count) {
    return 'History ($count)';
  }

  @override
  String get noActiveLoans => 'No active loans.';

  @override
  String get noLoansYet =>
      'No loans yet. Start from the catalog or scan an item code.';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueToday => 'Due today';

  @override
  String timeLeft(String duration) {
    return '$duration left';
  }

  @override
  String inTime(String duration) {
    return 'in $duration';
  }

  @override
  String overdueBy(String duration) {
    return '$duration overdue';
  }

  @override
  String returnBy(String date, String remaining) {
    return 'Return by $date, $remaining';
  }

  @override
  String get startAiReturn => 'Start AI return check';

  @override
  String get returnItem => 'Return item';

  @override
  String get reportDamageAction => 'Report existing damage';

  @override
  String get reportWindowClosedNote =>
      'The 24-hour window for reporting existing damage has closed.';

  @override
  String pickUpAt(String branch) {
    return 'Pick up at $branch';
  }

  @override
  String heldUntil(String date) {
    return 'held until $date';
  }

  @override
  String borrowedOn(String date) {
    return 'Borrowed $date';
  }

  @override
  String returnedOn(String date) {
    return 'Returned $date';
  }

  @override
  String missingList(String list) {
    return 'Missing: $list';
  }

  @override
  String codeLabel(String code) {
    return 'Code $code';
  }

  @override
  String studentNo(String no) {
    return 'Student no. $no';
  }

  @override
  String get yourActivity => 'Your activity';

  @override
  String get returnedStat => 'Returned';

  @override
  String get aboutApp =>
      'LabAI Tracker · Kinneret Academic College. Borrow with a QR scan, return with a photo check.';

  @override
  String get languageRow => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get aiReturnTitle => 'AI return check';

  @override
  String borrowedDue(String borrowed, String due) {
    return 'Borrowed $borrowed · due $due';
  }

  @override
  String get overdueNote => 'overdue';

  @override
  String get manualCheckBadge => 'Manual check · photo detection coming soon';

  @override
  String get scoreAllSet => 'All set';

  @override
  String get scoreAlmost => 'Almost there';

  @override
  String get scoreMissing => 'Items missing';

  @override
  String get tickEach => 'Tick each component you are returning.';

  @override
  String get allConfirmed => 'Every component is confirmed.';

  @override
  String get boxOk => 'OK';

  @override
  String get boxNeedsCheck => 'Needs check';

  @override
  String get boxMissing => 'Missing';

  @override
  String tapToChange(String name, String state) {
    return '$name, $state. Tap to change.';
  }

  @override
  String get graceInfo =>
      'Anything you reported as existing damage within the 24-hour window is not charged to you.';

  @override
  String get resetChecks => 'Reset checks';

  @override
  String get confirmReturn => 'Confirm return';

  @override
  String get reportAndReturn => 'Report & return';

  @override
  String get returnComplete => 'Return complete';

  @override
  String get sentToReview => 'Sent to staff review';

  @override
  String get returnCompleteBody =>
      'All components were confirmed. The loan is closed and the item is available again.';

  @override
  String notConfirmed(String list) {
    return 'Components not confirmed: $list.';
  }

  @override
  String get allReportedNote =>
      'All of them were reported as existing damage, so they will not be charged to you.';

  @override
  String get staffWillDecide =>
      'A staff member will check the item and decide.';

  @override
  String get confirmLoanTitle => 'Confirm loan';

  @override
  String returnByLabel(String date) {
    return 'Return by: $date';
  }

  @override
  String get checkIncludes =>
      'Before you confirm, check that the item includes:';

  @override
  String get loanRecorded => 'Loan recorded';

  @override
  String loanRecordedBody(String name, String code, String due) {
    return '$name, code $code.\nReturn by $due.\nFound a missing or damaged component? Report it in My loans within 24 hours from now.';
  }

  @override
  String canReportUntil(String date) {
    return 'You can report until $date.';
  }

  @override
  String get componentLabel => 'Component';

  @override
  String get chooseComponent => 'Choose a component';

  @override
  String get whatFound => 'What did you find?';

  @override
  String get whatFoundHint =>
      'For example: one sensor is missing, the cable is torn';

  @override
  String get describeProblem => 'Describe the problem, at least 5 characters';

  @override
  String get sendReport => 'Send report';

  @override
  String get reportSaved =>
      'Report saved. This component will not be charged to you on return.';

  @override
  String get itemNotFound => 'Item not found.';

  @override
  String get scanCodeTitle => 'Scan code';

  @override
  String get enterCodeTitle => 'Enter item code';

  @override
  String get itemCodeLabel => 'Item code';

  @override
  String get itemCodeHint => 'For example A-03';

  @override
  String get pointCamera => 'Point the camera at the code on the item';

  @override
  String get enterManually => 'Enter code manually';

  @override
  String codeNotRecognised(String code) {
    return 'The code $code is not recognised.';
  }

  @override
  String get welcomeTitle => 'Welcome to LabAI Tracker';

  @override
  String get fillDetails => 'Before your first loan, fill in your details.';

  @override
  String get fullName => 'Full name';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get studentNumber => 'Student number';

  @override
  String get studentNoInvalid => 'A student number has 6 to 9 digits';

  @override
  String get saveContinue => 'Save and continue';

  @override
  String get moreActivity => 'Active loans';
}
