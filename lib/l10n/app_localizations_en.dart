// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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

  @override
  String pricePerDayDeposit(String daily, String deposit) {
    return '$daily per day · deposit $deposit';
  }

  @override
  String get errNoPrice =>
      'The price of this device is not set yet. Please ask the lab staff.';

  @override
  String get reserveAction => 'Reserve';

  @override
  String get overdueBlocksNote =>
      'You have an overdue loan. Return it at the office; you cannot book new items until then.';

  @override
  String unitCodeLabel(String code) {
    return 'Unit $code';
  }

  @override
  String overdueDaysNote(int days, String date) {
    return '$days days overdue · was due $date';
  }

  @override
  String returnAtOfficeBy(String date) {
    return 'Return at the office by $date';
  }

  @override
  String bookingRange(String start, String end, int days) {
    return '$start – $end · $days days';
  }

  @override
  String get tapToShowQr => 'Tap to show your QR';

  @override
  String lateDaysNote(int days) {
    return '$days late days';
  }

  @override
  String depositRefundedNote(String amount) {
    return 'Deposit refunded: $amount';
  }

  @override
  String get cancelBookingTitle => 'Cancel this booking?';

  @override
  String get cancelBookingBody => 'The days will be free for other students.';

  @override
  String get keepBooking => 'Keep it';

  @override
  String get cancelBookingAction => 'Cancel booking';

  @override
  String get bookingCancelled => 'Booking cancelled.';

  @override
  String get bookingConfirmedTitle => 'Booking confirmed';

  @override
  String get bookingTitle => 'Booking';

  @override
  String get errReservationNotFound => 'Booking not found.';

  @override
  String get showQrAtOffice =>
      'Show this QR at the lab office to pick up the device.';

  @override
  String get bookingExpiredNote =>
      'This booking expired: it was not picked up before the deadline. The days are free again.';

  @override
  String get bookingCancelledNote => 'This booking was cancelled.';

  @override
  String get bookingActiveNote =>
      'The device was handed over to you. Return it at the office by the return date.';

  @override
  String get bookingReturnedNote => 'The device was returned. Thank you!';

  @override
  String get pickupDayTitle => 'Pickup day';

  @override
  String get returnDateLabel => 'Return date';

  @override
  String get durationTitle => 'Duration';

  @override
  String pickupDeadlineNote(int hour) {
    return 'Pick it up by $hour:00 on that day, or the booking expires.';
  }

  @override
  String get paymentTitle => 'Payment';

  @override
  String payAtOfficeNote(String amount) {
    return 'Pay $amount at the office before the handover.';
  }

  @override
  String get reserveTitle => 'Reserve a device';

  @override
  String get fewerDays => 'One day less';

  @override
  String get moreDays => 'One day more';

  @override
  String get pickReturnDate => 'Pick return date';

  @override
  String bookingSummaryDates(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String unitsFreeOnDays(int free, int total) {
    return '$free of $total units free on these days';
  }

  @override
  String get noUnitFreeOnDays => 'No unit is free on these days';

  @override
  String get tryOtherDays => 'Try another pickup day or fewer days.';

  @override
  String get payCash => 'Cash';

  @override
  String get payVisa => 'Visa';

  @override
  String get installmentsLabel => 'Installments';

  @override
  String installmentsCount(int n) {
    return '$n installments';
  }

  @override
  String installmentsRule(int max) {
    return 'Up to $max (one per 30 days of rental).';
  }

  @override
  String priceRent(String daily, int days) {
    return 'Rent ($daily × $days days)';
  }

  @override
  String get priceDeposit => 'Deposit (refundable)';

  @override
  String get priceDueAtHandover => 'To pay at the office';

  @override
  String priceLaterInstallments(int count) {
    return 'Later installments ($count)';
  }

  @override
  String get cashExplain =>
      'Cash: the whole rent plus the deposit at the office before the handover.';

  @override
  String visaExplain(int count) {
    return 'Visa in $count installments: the first installment and the deposit before the handover; the staff records the rest. The app never stores card data.';
  }

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get noCardNote =>
      'No payment is made in the app. You pay at the lab office.';

  @override
  String get rentLabel => 'Rent';

  @override
  String installmentNumber(int number, int total) {
    return 'Installment $number of $total';
  }

  @override
  String get depositRefunded => 'Deposit refunded';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusExpired => 'Expired';

  @override
  String refundToStudent(String amount) {
    return 'Refund to the student: $amount';
  }

  @override
  String extraOwedNote(String amount) {
    return 'The deposit does not cover everything: $amount still owed.';
  }

  @override
  String returnDueSummary(String date) {
    return 'Due back on $date';
  }

  @override
  String get settlementTitle => 'Deposit settlement';

  @override
  String get damageChargeLabel => 'Damage charge';

  @override
  String get staffNoteLabel => 'Staff note (optional)';

  @override
  String lateFeeLabel(int days, String daily) {
    return 'Late days: $days × $daily';
  }

  @override
  String unpaidRentNote(String amount) {
    return 'Unpaid rent installments remain: $amount. Collect them before closing.';
  }

  @override
  String get errNotReserved =>
      'This booking is not waiting for pickup (already handled).';

  @override
  String get errNotActive => 'This booking is not an active loan.';

  @override
  String get errExpired =>
      'This booking expired because it was not picked up before 21:00 on its first day.';

  @override
  String get errNoUnitFree =>
      'No unit is free on these days. Choose other days.';

  @override
  String errMaxOpen(int max) {
    return 'You already have $max open bookings or loans. Finish one before booking another.';
  }

  @override
  String get errHasOverdue =>
      'You have an overdue loan. Return it before booking again.';

  @override
  String get errStartInPast => 'The pickup day cannot be in the past.';

  @override
  String errStartTooFar(int days) {
    return 'You can book at most $days days ahead.';
  }

  @override
  String get errNoDays => 'Choose at least one day.';

  @override
  String get errBadInstallments =>
      'Too many installments for this rental length.';

  @override
  String get errPaymentNotRecorded =>
      'Record the payment first, then hand over the device.';

  @override
  String get errWrongModel =>
      'This device is a different model than the one booked. Hand over a unit of the booked model.';

  @override
  String get errUnitBusy =>
      'This unit is booked by someone else on those days.';

  @override
  String get errUnitUnavailable =>
      'This unit is on loan or in maintenance and cannot be handed over.';

  @override
  String get errCannotCancel => 'This booking can no longer be cancelled.';

  @override
  String get paymentRecorded => 'Payment recorded.';

  @override
  String get scanDeviceTitle => 'Scan the device';

  @override
  String scanDeviceHint(String code) {
    return 'Scan the sticker of the device you hand over (reserved: $code).';
  }

  @override
  String get handoverDone => 'Handed over';

  @override
  String handoverDoneSwapped(String code) {
    return 'The student received unit $code instead of the reserved one. The booking was updated.';
  }

  @override
  String handoverDoneBody(String code) {
    return 'Unit $code is now on loan to the student.';
  }

  @override
  String get handoverTitle => 'Handover';

  @override
  String get studentLabel => 'Student';

  @override
  String get reservedUnitLabel => 'Reserved unit';

  @override
  String get step1Payment => '1. Payment';

  @override
  String get step2Device => '2. Device';

  @override
  String get step2Explain =>
      'Scan the device sticker. It must be the reserved unit or a free unit of the same model.';

  @override
  String recordPaymentButton(String amount) {
    return 'Record payment received ($amount)';
  }

  @override
  String get scanDeviceButton => 'Scan device and hand over';

  @override
  String get scanReservationQr => 'Scan QR';

  @override
  String tabPickups(int count) {
    return 'Pickups ($count)';
  }

  @override
  String tabActive(int count) {
    return 'Active ($count)';
  }

  @override
  String tabOverdue(int count) {
    return 'Overdue ($count)';
  }

  @override
  String get noPickups => 'No bookings waiting for pickup.';

  @override
  String get noOverdue => 'No overdue loans.';

  @override
  String get pickupToday => 'Pickup today';

  @override
  String paymentPending(String amount) {
    return 'Payment not recorded yet: $amount due';
  }

  @override
  String recordInstallment(int number, String amount) {
    return 'Record installment $number ($amount)';
  }

  @override
  String get notifPickupTitle => 'Pick up your device today';

  @override
  String get notifReturnTomorrowTitle => 'Return due tomorrow';

  @override
  String get notifReturnTodayTitle => 'Return your device today';

  @override
  String notifPickupBody(String name, int hour) {
    return '$name: pick it up at the lab office by $hour:00 or the booking expires.';
  }

  @override
  String notifReturnTomorrowBody(String name) {
    return '$name is due back tomorrow.';
  }

  @override
  String notifReturnTodayBody(String name) {
    return '$name is due back today. Late days are charged.';
  }

  @override
  String get notifChannelName => 'Booking reminders';

  @override
  String get whoAreYou => 'Who are you?';

  @override
  String get iAmStudent => 'Student';

  @override
  String get iAmStudentHint => 'Borrow lab equipment';

  @override
  String get iAmStaff => 'Staff';

  @override
  String get iAmStaffHint => 'Sign in with the code from the admin';

  @override
  String get staffLoginTitle => 'Staff sign-in';

  @override
  String get staffLoginHint => 'Enter your full name and your 6-digit code.';

  @override
  String get staffCodeLabel => 'Login code (6 digits)';

  @override
  String get staffCodeWrong => 'The login code is not correct.';

  @override
  String get staffLoginAction => 'Sign in';

  @override
  String get logoutAction => 'Sign out';

  @override
  String get logoutTitle => 'Sign out?';

  @override
  String get logoutBody =>
      'You will return to the language screen and sign in again.';

  @override
  String get navAdmin => 'Admin';

  @override
  String get addStaffTitle => 'Add a staff member';

  @override
  String get addStaffAction => 'Add staff';

  @override
  String get roleStaff => 'Staff';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get memberActive => 'Active';

  @override
  String get memberDisabled => 'Disabled';

  @override
  String addedOn(String date) {
    return 'Added $date';
  }

  @override
  String get newCodeAction => 'New code';

  @override
  String get newCodeTitle => 'Generate a new code?';

  @override
  String newCodeBody(String name) {
    return 'The old code of $name stops working at once and a new one is created.';
  }

  @override
  String codeForTitle(String name) {
    return 'Code for $name';
  }

  @override
  String get codeShownOnce =>
      'This code is shown only once. Copy it and give it to the person.';

  @override
  String get copyCode => 'Copy';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get cannotDisableSelf => 'You cannot disable yourself.';

  @override
  String get noStaffYet => 'No staff members yet.';

  @override
  String get you => 'you';

  @override
  String get reserveStudentsOnly => 'Reserving is available to students only';

  @override
  String get iAmAdmin => 'Admin';

  @override
  String get iAmAdminHint => 'Manage staff and codes';

  @override
  String get adminLoginTitle => 'Admin sign-in';

  @override
  String get adminLoginHint =>
      'Enter your full name and your admin 6-digit code.';

  @override
  String get adminCodeNotAdmin => 'This code is not for an admin.';

  @override
  String get staffCodeUseAdmin =>
      'This code is not valid for staff. If you are an admin, use the Admin option.';

  @override
  String get shiftCardTitle => 'Work shift';

  @override
  String get startShift => 'Start shift';

  @override
  String get endShift => 'End shift';

  @override
  String get shiftNone => 'No shift is open.';

  @override
  String get shiftStarted => 'Shift started.';

  @override
  String get shiftEnded => 'Shift ended.';

  @override
  String get endShiftTitle => 'End this shift?';

  @override
  String get endShiftBody =>
      'The end time is recorded now and cannot be changed by you.';

  @override
  String hoursThisMonth(String hours) {
    return 'Hours this month: $hours';
  }

  @override
  String get noShiftsThisMonth => 'No shifts this month yet.';

  @override
  String get shiftInProgress => 'In progress';

  @override
  String shiftCorrectedBy(String name) {
    return 'Corrected by $name';
  }

  @override
  String get hourlyWageLabel => 'Hourly wage (₪)';

  @override
  String get hourlyWageInvalid => 'Enter a wage from 0 to 1000.';

  @override
  String hourlyWageValue(String amount) {
    return '₪ $amount per hour';
  }

  @override
  String get hourlyWageNotSet => 'Hourly wage not set';

  @override
  String get editWageAction => 'Hourly wage';

  @override
  String get wageSaved => 'Wage saved.';

  @override
  String get saveAction => 'Save';

  @override
  String get hoursAndPayroll => 'Hours and payroll';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get colEmployee => 'Employee';

  @override
  String get colShifts => 'Shifts';

  @override
  String get colHours => 'Hours';

  @override
  String get colWage => 'Wage/h';

  @override
  String get colSalary => 'Salary';

  @override
  String get payrollTotal => 'Total';

  @override
  String get noShiftsInMonth => 'No shifts in this month.';

  @override
  String openShiftsNote(int count) {
    return '$count open shift(s) are not counted until they are closed.';
  }

  @override
  String get closeShiftAction => 'Close shift';

  @override
  String get editShiftTimes => 'Correct times';

  @override
  String get shiftStartLabel => 'Start';

  @override
  String get shiftEndLabel => 'End';

  @override
  String get shiftEndBeforeStart =>
      'The end must be after the start and not in the future.';

  @override
  String get shiftCorrected => 'Shift updated.';

  @override
  String shiftHours(String hm) {
    return '$hm h';
  }

  @override
  String welcomeTo(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String aboutApp(String appName) {
    return '$appName · Kinneret Academic College. Borrow with a QR scan, return with a photo check.';
  }

  @override
  String get navMyShift => 'My shift';

  @override
  String get takeBreak => 'Break';

  @override
  String get resumeShift => 'Resume';

  @override
  String get statusWorking => 'Working';

  @override
  String get statusOnBreak => 'On a break';

  @override
  String get breakStarted => 'Break started.';

  @override
  String get breakEnded => 'Back to work.';

  @override
  String breakDuration(String hm) {
    return 'Break: $hm';
  }

  @override
  String shiftsCount(int count) {
    return 'Shifts: $count';
  }

  @override
  String get workTasks => 'Work tasks';

  @override
  String get myShiftsThisMonth => 'My shifts this month';

  @override
  String get pickupsAndReturns => 'Pickups and returns';

  @override
  String get removeStaffAction => 'Remove staff';

  @override
  String get removeStaffTitle => 'Remove this person?';

  @override
  String removeStaffBody(String name) {
    return 'Do you want to remove $name? They will not be able to sign in any more.';
  }

  @override
  String staffRemoved(String name) {
    return '$name was removed.';
  }

  @override
  String get accessLostTitle => 'Access removed';

  @override
  String get accessLostBody =>
      'Your access was removed or disabled by the admin. You will be signed out.';

  @override
  String get cartTitle => 'Booking basket';

  @override
  String cartTooltip(int count) {
    return 'Booking basket, $count devices';
  }

  @override
  String get cartAddAction => 'Add to basket';

  @override
  String get cartAdded => 'Added to the basket';

  @override
  String cartFullNote(int max) {
    return 'The basket holds up to $max devices.';
  }

  @override
  String get cartEmptyTitle => 'Your basket is empty';

  @override
  String get cartEmptyHint =>
      'Open a device page and tap \"Add to basket\" to book several devices at once.';

  @override
  String get cartSameDatesNote =>
      'One pickup day and one duration apply to all devices.';

  @override
  String cartDevicesHeading(int count) {
    return 'Devices ($count)';
  }

  @override
  String get cartAvailable => 'Available on these dates';

  @override
  String get cartUnavailable => 'Not available on these dates';

  @override
  String get cartRemoveTooltip => 'Remove from basket';

  @override
  String cartDeviceCost(String rent, String deposit) {
    return 'Rent $rent · deposit $deposit';
  }

  @override
  String get cartNoPrice =>
      'This device has no price yet; remove it to continue.';

  @override
  String get cartTotalRent => 'Total rent';

  @override
  String get cartTotalDeposit => 'Total deposit (20%)';

  @override
  String get cartGrandTotal => 'Grand total';

  @override
  String cartConfirmAction(int count) {
    return 'Confirm booking of $count devices';
  }

  @override
  String get cartBlockedUnavailable =>
      'Remove the red device or change the dates to continue.';

  @override
  String cartBlockedLimit(int open, int items, int max) {
    return 'You have $open open bookings. With $items devices in the basket you would pass the limit of $max. Remove devices or finish a booking first.';
  }

  @override
  String get groupBookingTitle => 'Group booking';

  @override
  String get groupBookingConfirmed => 'Booking confirmed';

  @override
  String groupDevicesCount(int count) {
    return '$count devices';
  }

  @override
  String groupBadge(int count) {
    return 'Group booking · $count devices';
  }

  @override
  String get groupQrNote =>
      'One QR code for all devices. Show it at the office.';

  @override
  String get groupTotalLabel => 'Total of all devices';

  @override
  String get groupPaymentsHeading => 'Payment for all devices';

  @override
  String get groupHandoverTitle => 'Group handover';

  @override
  String get groupNotFound => 'No bookings found for this group code.';

  @override
  String groupRecordPayment(String amount) {
    return 'Record payment for all devices ($amount)';
  }

  @override
  String get groupScanStep => 'Scan the sticker of each device';

  @override
  String get groupScanStepExplain =>
      'Scan one device at a time. When all are scanned, hand them over together.';

  @override
  String get groupScanDevice => 'Scan';

  @override
  String groupScannedUnit(String unit) {
    return 'Scanned: $unit';
  }

  @override
  String groupHandOverAll(int count) {
    return 'Hand over all $count devices';
  }

  @override
  String get groupHandoverDone => 'All devices handed over';

  @override
  String groupHandoverDoneBody(int count) {
    return '$count devices were handed over together.';
  }

  @override
  String get errTooManyInGroup => 'A basket holds between 1 and 3 devices.';

  @override
  String get errDuplicateUnit =>
      'The same device was scanned twice. Scan each device once.';

  @override
  String get groupReturnTitle => 'Group return';

  @override
  String get groupReturnHint =>
      'Receive each device back one by one: tap a device.';

  @override
  String get favTooltipAdd => 'Add to favorites';

  @override
  String get favTooltipRemove => 'Remove from favorites';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'No favorites yet';

  @override
  String get favoritesEmptyHint => 'Tap the heart on a device to keep it here.';

  @override
  String favoritesCount(int count, int max) {
    return '$count of $max favorites';
  }

  @override
  String favAvailableNow(int free, int total) {
    return '$free of $total available now';
  }

  @override
  String get favNotifySwitch => 'Notify me when available';

  @override
  String get favNotifyNote =>
      'We\'ll send you a notification when it\'s available.';

  @override
  String favLimitReached(int max) {
    return 'You can keep up to $max favorites. Remove one first.';
  }

  @override
  String favAvailableBanner(String model) {
    return '$model is available now';
  }

  @override
  String get notifAvailableTitle => 'Now available';

  @override
  String notifAvailableBody(String model) {
    return '$model is available now. Tap to open it.';
  }

  @override
  String get notifPermTitle => 'Notifications are off';

  @override
  String get notifPermBody =>
      'To get a notification when a device becomes available, allow notifications for this app in the phone settings. Without it you still see a bar on the home screen when you open the app.';

  @override
  String get notifOpenSettings => 'Open settings';

  @override
  String get chatWithStaff => 'Chat with staff';

  @override
  String get chatEmpty => 'No messages yet.';

  @override
  String get chatHint => 'Write a message…';

  @override
  String chatCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get chatSend => 'Send';

  @override
  String get chatAttachBooking => 'Attach a booking';

  @override
  String get chatAttachedBooking => 'A booking is attached';

  @override
  String get chatRemoveAttachment => 'Remove the attachment';

  @override
  String get chatPickBooking => 'Choose a booking';

  @override
  String get chatNoBookings => 'You have no bookings yet.';

  @override
  String chatBookingChip(String model, String range) {
    return 'Booking: $model · $range';
  }

  @override
  String get chatBookingLoading => 'Booking…';

  @override
  String get chatEmptyError => 'Write a message first.';

  @override
  String chatTooLong(int max) {
    return 'A message can have up to $max characters.';
  }

  @override
  String chatTooltip(int count) {
    return 'Chat with staff, $count unread';
  }

  @override
  String get chatInboxTitle => 'Message inbox';

  @override
  String chatInboxUnread(int count) {
    return '$count unread';
  }

  @override
  String get chatInboxEmpty => 'No conversations here.';

  @override
  String chatFilterOpen(int count) {
    return 'Open ($count)';
  }

  @override
  String chatFilterResolved(int count) {
    return 'Resolved ($count)';
  }

  @override
  String get chatMarkResolved => 'Mark as resolved';

  @override
  String get chatReopen => 'Reopen';

  @override
  String get chatResolvedNote =>
      'Marked as resolved. A new message from the student opens it again.';

  @override
  String chatStudentInfo(String name) {
    return 'Student: $name';
  }

  @override
  String chatOpenBookings(int count) {
    return '$count open bookings';
  }

  @override
  String chatNotifTitleStaff(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNotifTitleStudent => 'New reply from the staff';
}
