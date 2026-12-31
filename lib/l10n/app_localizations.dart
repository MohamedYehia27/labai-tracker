import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('he')
  ];

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @errPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission denied. Check the Firestore security rules.'**
  String get errPermission;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get errNetwork;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again in a moment.'**
  String get errGeneric;

  /// No description provided for @errItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item was not found in the system.'**
  String get errItemNotFound;

  /// No description provided for @errItemOnLoan.
  ///
  /// In en, this message translates to:
  /// **'This item is on loan right now.'**
  String get errItemOnLoan;

  /// No description provided for @errLoanNotFound.
  ///
  /// In en, this message translates to:
  /// **'Loan not found.'**
  String get errLoanNotFound;

  /// No description provided for @errLoanReturned.
  ///
  /// In en, this message translates to:
  /// **'This loan was already returned.'**
  String get errLoanReturned;

  /// No description provided for @errReportWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'The 24-hour reporting window has closed. Please contact the lab staff.'**
  String get errReportWindowClosed;

  /// No description provided for @errAlreadyReported.
  ///
  /// In en, this message translates to:
  /// **'A report for this component was already sent for this loan.'**
  String get errAlreadyReported;

  /// No description provided for @errNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This item is not available right now. Its status: {status}.'**
  String errNotAvailable(String status);

  /// No description provided for @errNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'This item needs staff approval. Borrowing with approval arrives in the next sprint, for now please ask the lab staff.'**
  String get errNeedsApproval;

  /// No description provided for @errMaxLoans.
  ///
  /// In en, this message translates to:
  /// **'You reached the maximum of {max} active loans. Return an item before borrowing a new one.'**
  String errMaxLoans(int max);

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// No description provided for @statusBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get statusBorrowed;

  /// No description provided for @statusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get statusInReview;

  /// No description provided for @statusBroken.
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get statusBroken;

  /// No description provided for @loanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get loanActive;

  /// No description provided for @loanInReview.
  ///
  /// In en, this message translates to:
  /// **'In staff review'**
  String get loanInReview;

  /// No description provided for @loanReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get loanReturned;

  /// No description provided for @loanReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get loanReserved;

  /// No description provided for @catalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'The catalog is empty. Debug builds fill it with sample equipment on the first run.'**
  String get catalogEmpty;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @hiUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String hiUser(String name);

  /// No description provided for @searchHintLoading.
  ///
  /// In en, this message translates to:
  /// **'Search items: laptops, Pi, sensors…'**
  String get searchHintLoading;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count} items: laptops, Pi, sensors…'**
  String searchHint(int count);

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No new notifications.'**
  String get noNotifications;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @laptopsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Laptops available'**
  String get laptopsAvailable;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {models}'**
  String seeAll(String models);

  /// No description provided for @kitsBoards.
  ///
  /// In en, this message translates to:
  /// **'Kits & boards'**
  String get kitsBoards;

  /// No description provided for @statAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get statAvailableNow;

  /// No description provided for @statLabBranches.
  ///
  /// In en, this message translates to:
  /// **'Lab branches'**
  String get statLabBranches;

  /// No description provided for @statYourLoans.
  ///
  /// In en, this message translates to:
  /// **'Your loans'**
  String get statYourLoans;

  /// No description provided for @modelsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 model} other{{count} models}}'**
  String modelsCount(int count);

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}}'**
  String unitsCount(int count);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @hoursCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hoursCount(int count);

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutesCount(int count);

  /// No description provided for @freeNowCount.
  ///
  /// In en, this message translates to:
  /// **'{count} free now'**
  String freeNowCount(int count);

  /// No description provided for @catalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get catalogTitle;

  /// No description provided for @loadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingTitle;

  /// No description provided for @searchByHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, spec or tag'**
  String get searchByHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterFreeNow.
  ///
  /// In en, this message translates to:
  /// **'Free now'**
  String get filterFreeNow;

  /// No description provided for @filterMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get filterMacos;

  /// No description provided for @filterWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get filterWindows;

  /// No description provided for @filterLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get filterLinux;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No models match your search or filters.'**
  String get noMatches;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @freeOf.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} free'**
  String freeOf(int free, int total);

  /// No description provided for @ofTotalFree.
  ///
  /// In en, this message translates to:
  /// **'of {total} free'**
  String ofTotalFree(int total);

  /// No description provided for @chooseConfig.
  ///
  /// In en, this message translates to:
  /// **'Choose configuration'**
  String get chooseConfig;

  /// No description provided for @pickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to pick it up'**
  String get pickupTitle;

  /// No description provided for @branchFree.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String branchFree(int count);

  /// No description provided for @noUnitsConfig.
  ///
  /// In en, this message translates to:
  /// **'No units of this configuration yet.'**
  String get noUnitsConfig;

  /// No description provided for @inTheBox.
  ///
  /// In en, this message translates to:
  /// **'In the box · checked by AI on return'**
  String get inTheBox;

  /// No description provided for @similarModels.
  ///
  /// In en, this message translates to:
  /// **'Similar models'**
  String get similarModels;

  /// No description provided for @loanPeriod.
  ///
  /// In en, this message translates to:
  /// **'Loan period {duration}'**
  String loanPeriod(String duration);

  /// No description provided for @scanToBorrow.
  ///
  /// In en, this message translates to:
  /// **'Scan QR to borrow'**
  String get scanToBorrow;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQr;

  /// No description provided for @modelNotFound.
  ///
  /// In en, this message translates to:
  /// **'Model not found.'**
  String get modelNotFound;

  /// No description provided for @defaultConfigName.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get defaultConfigName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get navCatalog;

  /// No description provided for @navMyLoans.
  ///
  /// In en, this message translates to:
  /// **'My loans'**
  String get navMyLoans;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @statActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statActive;

  /// No description provided for @statReadyPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready to pick up'**
  String get statReadyPickup;

  /// No description provided for @statReturnedOnTime.
  ///
  /// In en, this message translates to:
  /// **'Returned on time'**
  String get statReturnedOnTime;

  /// No description provided for @activeLoansHeading.
  ///
  /// In en, this message translates to:
  /// **'Active loans ({count})'**
  String activeLoansHeading(int count);

  /// No description provided for @reservedHeading.
  ///
  /// In en, this message translates to:
  /// **'Reserved ({count})'**
  String reservedHeading(int count);

  /// No description provided for @historyHeading.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String historyHeading(int count);

  /// No description provided for @noActiveLoans.
  ///
  /// In en, this message translates to:
  /// **'No active loans.'**
  String get noActiveLoans;

  /// No description provided for @noLoansYet.
  ///
  /// In en, this message translates to:
  /// **'No loans yet. Start from the catalog or scan an item code.'**
  String get noLoansYet;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String timeLeft(String duration);

  /// No description provided for @inTime.
  ///
  /// In en, this message translates to:
  /// **'in {duration}'**
  String inTime(String duration);

  /// No description provided for @overdueBy.
  ///
  /// In en, this message translates to:
  /// **'{duration} overdue'**
  String overdueBy(String duration);

  /// No description provided for @returnBy.
  ///
  /// In en, this message translates to:
  /// **'Return by {date}, {remaining}'**
  String returnBy(String date, String remaining);

  /// No description provided for @startAiReturn.
  ///
  /// In en, this message translates to:
  /// **'Start AI return check'**
  String get startAiReturn;

  /// No description provided for @returnItem.
  ///
  /// In en, this message translates to:
  /// **'Return item'**
  String get returnItem;

  /// No description provided for @reportDamageAction.
  ///
  /// In en, this message translates to:
  /// **'Report existing damage'**
  String get reportDamageAction;

  /// No description provided for @reportWindowClosedNote.
  ///
  /// In en, this message translates to:
  /// **'The 24-hour window for reporting existing damage has closed.'**
  String get reportWindowClosedNote;

  /// No description provided for @pickUpAt.
  ///
  /// In en, this message translates to:
  /// **'Pick up at {branch}'**
  String pickUpAt(String branch);

  /// No description provided for @heldUntil.
  ///
  /// In en, this message translates to:
  /// **'held until {date}'**
  String heldUntil(String date);

  /// No description provided for @borrowedOn.
  ///
  /// In en, this message translates to:
  /// **'Borrowed {date}'**
  String borrowedOn(String date);

  /// No description provided for @returnedOn.
  ///
  /// In en, this message translates to:
  /// **'Returned {date}'**
  String returnedOn(String date);

  /// No description provided for @missingList.
  ///
  /// In en, this message translates to:
  /// **'Missing: {list}'**
  String missingList(String list);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String codeLabel(String code);

  /// No description provided for @studentNo.
  ///
  /// In en, this message translates to:
  /// **'Student no. {no}'**
  String studentNo(String no);

  /// No description provided for @yourActivity.
  ///
  /// In en, this message translates to:
  /// **'Your activity'**
  String get yourActivity;

  /// No description provided for @returnedStat.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returnedStat;

  /// No description provided for @languageRow.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageRow;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @aiReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'AI return check'**
  String get aiReturnTitle;

  /// No description provided for @borrowedDue.
  ///
  /// In en, this message translates to:
  /// **'Borrowed {borrowed} · due {due}'**
  String borrowedDue(String borrowed, String due);

  /// No description provided for @overdueNote.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get overdueNote;

  /// No description provided for @manualCheckBadge.
  ///
  /// In en, this message translates to:
  /// **'Manual check · photo detection coming soon'**
  String get manualCheckBadge;

  /// No description provided for @scoreAllSet.
  ///
  /// In en, this message translates to:
  /// **'All set'**
  String get scoreAllSet;

  /// No description provided for @scoreAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get scoreAlmost;

  /// No description provided for @scoreMissing.
  ///
  /// In en, this message translates to:
  /// **'Items missing'**
  String get scoreMissing;

  /// No description provided for @tickEach.
  ///
  /// In en, this message translates to:
  /// **'Tick each component you are returning.'**
  String get tickEach;

  /// No description provided for @allConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Every component is confirmed.'**
  String get allConfirmed;

  /// No description provided for @boxOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get boxOk;

  /// No description provided for @boxNeedsCheck.
  ///
  /// In en, this message translates to:
  /// **'Needs check'**
  String get boxNeedsCheck;

  /// No description provided for @boxMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get boxMissing;

  /// No description provided for @tapToChange.
  ///
  /// In en, this message translates to:
  /// **'{name}, {state}. Tap to change.'**
  String tapToChange(String name, String state);

  /// No description provided for @graceInfo.
  ///
  /// In en, this message translates to:
  /// **'Anything you reported as existing damage within the 24-hour window is not charged to you.'**
  String get graceInfo;

  /// No description provided for @resetChecks.
  ///
  /// In en, this message translates to:
  /// **'Reset checks'**
  String get resetChecks;

  /// No description provided for @confirmReturn.
  ///
  /// In en, this message translates to:
  /// **'Confirm return'**
  String get confirmReturn;

  /// No description provided for @reportAndReturn.
  ///
  /// In en, this message translates to:
  /// **'Report & return'**
  String get reportAndReturn;

  /// No description provided for @returnComplete.
  ///
  /// In en, this message translates to:
  /// **'Return complete'**
  String get returnComplete;

  /// No description provided for @sentToReview.
  ///
  /// In en, this message translates to:
  /// **'Sent to staff review'**
  String get sentToReview;

  /// No description provided for @returnCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'All components were confirmed. The loan is closed and the item is available again.'**
  String get returnCompleteBody;

  /// No description provided for @notConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Components not confirmed: {list}.'**
  String notConfirmed(String list);

  /// No description provided for @allReportedNote.
  ///
  /// In en, this message translates to:
  /// **'All of them were reported as existing damage, so they will not be charged to you.'**
  String get allReportedNote;

  /// No description provided for @staffWillDecide.
  ///
  /// In en, this message translates to:
  /// **'A staff member will check the item and decide.'**
  String get staffWillDecide;

  /// No description provided for @confirmLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm loan'**
  String get confirmLoanTitle;

  /// No description provided for @returnByLabel.
  ///
  /// In en, this message translates to:
  /// **'Return by: {date}'**
  String returnByLabel(String date);

  /// No description provided for @checkIncludes.
  ///
  /// In en, this message translates to:
  /// **'Before you confirm, check that the item includes:'**
  String get checkIncludes;

  /// No description provided for @loanRecorded.
  ///
  /// In en, this message translates to:
  /// **'Loan recorded'**
  String get loanRecorded;

  /// No description provided for @loanRecordedBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, code {code}.\nReturn by {due}.\nFound a missing or damaged component? Report it in My loans within 24 hours from now.'**
  String loanRecordedBody(String name, String code, String due);

  /// No description provided for @canReportUntil.
  ///
  /// In en, this message translates to:
  /// **'You can report until {date}.'**
  String canReportUntil(String date);

  /// No description provided for @componentLabel.
  ///
  /// In en, this message translates to:
  /// **'Component'**
  String get componentLabel;

  /// No description provided for @chooseComponent.
  ///
  /// In en, this message translates to:
  /// **'Choose a component'**
  String get chooseComponent;

  /// No description provided for @whatFound.
  ///
  /// In en, this message translates to:
  /// **'What did you find?'**
  String get whatFound;

  /// No description provided for @whatFoundHint.
  ///
  /// In en, this message translates to:
  /// **'For example: one sensor is missing, the cable is torn'**
  String get whatFoundHint;

  /// No description provided for @describeProblem.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem, at least 5 characters'**
  String get describeProblem;

  /// No description provided for @sendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get sendReport;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved. This component will not be charged to you on return.'**
  String get reportSaved;

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found.'**
  String get itemNotFound;

  /// No description provided for @scanCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get scanCodeTitle;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter item code'**
  String get enterCodeTitle;

  /// No description provided for @itemCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Item code'**
  String get itemCodeLabel;

  /// No description provided for @itemCodeHint.
  ///
  /// In en, this message translates to:
  /// **'For example A-03'**
  String get itemCodeHint;

  /// No description provided for @pointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the code on the item'**
  String get pointCamera;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter code manually'**
  String get enterManually;

  /// No description provided for @codeNotRecognised.
  ///
  /// In en, this message translates to:
  /// **'The code {code} is not recognised.'**
  String codeNotRecognised(String code);

  /// No description provided for @fillDetails.
  ///
  /// In en, this message translates to:
  /// **'Before your first loan, fill in your details.'**
  String get fillDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @studentNumber.
  ///
  /// In en, this message translates to:
  /// **'Student number'**
  String get studentNumber;

  /// No description provided for @studentNoInvalid.
  ///
  /// In en, this message translates to:
  /// **'A student number has 6 to 9 digits'**
  String get studentNoInvalid;

  /// No description provided for @saveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveContinue;

  /// No description provided for @moreActivity.
  ///
  /// In en, this message translates to:
  /// **'Active loans'**
  String get moreActivity;

  /// No description provided for @pricePerDayDeposit.
  ///
  /// In en, this message translates to:
  /// **'{daily} per day · deposit {deposit}'**
  String pricePerDayDeposit(String daily, String deposit);

  /// No description provided for @errNoPrice.
  ///
  /// In en, this message translates to:
  /// **'The price of this device is not set yet. Please ask the lab staff.'**
  String get errNoPrice;

  /// No description provided for @reserveAction.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get reserveAction;

  /// No description provided for @overdueBlocksNote.
  ///
  /// In en, this message translates to:
  /// **'You have an overdue loan. Return it at the office; you cannot book new items until then.'**
  String get overdueBlocksNote;

  /// No description provided for @unitCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit {code}'**
  String unitCodeLabel(String code);

  /// No description provided for @overdueDaysNote.
  ///
  /// In en, this message translates to:
  /// **'{days} days overdue · was due {date}'**
  String overdueDaysNote(int days, String date);

  /// No description provided for @returnAtOfficeBy.
  ///
  /// In en, this message translates to:
  /// **'Return at the office by {date}'**
  String returnAtOfficeBy(String date);

  /// No description provided for @bookingRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} · {days} days'**
  String bookingRange(String start, String end, int days);

  /// No description provided for @tapToShowQr.
  ///
  /// In en, this message translates to:
  /// **'Tap to show your QR'**
  String get tapToShowQr;

  /// No description provided for @lateDaysNote.
  ///
  /// In en, this message translates to:
  /// **'{days} late days'**
  String lateDaysNote(int days);

  /// No description provided for @depositRefundedNote.
  ///
  /// In en, this message translates to:
  /// **'Deposit refunded: {amount}'**
  String depositRefundedNote(String amount);

  /// No description provided for @cancelBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelBookingTitle;

  /// No description provided for @cancelBookingBody.
  ///
  /// In en, this message translates to:
  /// **'The days will be free for other students.'**
  String get cancelBookingBody;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepBooking;

  /// No description provided for @cancelBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBookingAction;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get bookingCancelled;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get bookingConfirmedTitle;

  /// No description provided for @bookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get bookingTitle;

  /// No description provided for @errReservationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Booking not found.'**
  String get errReservationNotFound;

  /// No description provided for @showQrAtOffice.
  ///
  /// In en, this message translates to:
  /// **'Show this QR at the lab office to pick up the device.'**
  String get showQrAtOffice;

  /// No description provided for @bookingExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'This booking expired: it was not picked up before the deadline. The days are free again.'**
  String get bookingExpiredNote;

  /// No description provided for @bookingCancelledNote.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled.'**
  String get bookingCancelledNote;

  /// No description provided for @bookingActiveNote.
  ///
  /// In en, this message translates to:
  /// **'The device was handed over to you. Return it at the office by the return date.'**
  String get bookingActiveNote;

  /// No description provided for @bookingReturnedNote.
  ///
  /// In en, this message translates to:
  /// **'The device was returned. Thank you!'**
  String get bookingReturnedNote;

  /// No description provided for @pickupDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup day'**
  String get pickupDayTitle;

  /// No description provided for @returnDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Return date'**
  String get returnDateLabel;

  /// No description provided for @durationTitle.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationTitle;

  /// No description provided for @pickupDeadlineNote.
  ///
  /// In en, this message translates to:
  /// **'Pick it up by {hour}:00 on that day, or the booking expires.'**
  String pickupDeadlineNote(int hour);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @payAtOfficeNote.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} at the office before the handover.'**
  String payAtOfficeNote(String amount);

  /// No description provided for @reserveTitle.
  ///
  /// In en, this message translates to:
  /// **'Reserve a device'**
  String get reserveTitle;

  /// No description provided for @fewerDays.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get fewerDays;

  /// No description provided for @moreDays.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get moreDays;

  /// No description provided for @pickReturnDate.
  ///
  /// In en, this message translates to:
  /// **'Pick return date'**
  String get pickReturnDate;

  /// No description provided for @bookingSummaryDates.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String bookingSummaryDates(String start, String end);

  /// No description provided for @unitsFreeOnDays.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} units free on these days'**
  String unitsFreeOnDays(int free, int total);

  /// No description provided for @noUnitFreeOnDays.
  ///
  /// In en, this message translates to:
  /// **'No unit is free on these days'**
  String get noUnitFreeOnDays;

  /// No description provided for @tryOtherDays.
  ///
  /// In en, this message translates to:
  /// **'Try another pickup day or fewer days.'**
  String get tryOtherDays;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get payVisa;

  /// No description provided for @installmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get installmentsLabel;

  /// No description provided for @installmentsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} installments'**
  String installmentsCount(int n);

  /// No description provided for @installmentsRule.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} (one per 30 days of rental).'**
  String installmentsRule(int max);

  /// No description provided for @priceRent.
  ///
  /// In en, this message translates to:
  /// **'Rent ({daily} × {days} days)'**
  String priceRent(String daily, int days);

  /// No description provided for @priceDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit (refundable)'**
  String get priceDeposit;

  /// No description provided for @priceDueAtHandover.
  ///
  /// In en, this message translates to:
  /// **'To pay at the office'**
  String get priceDueAtHandover;

  /// No description provided for @priceLaterInstallments.
  ///
  /// In en, this message translates to:
  /// **'Later installments ({count})'**
  String priceLaterInstallments(int count);

  /// No description provided for @cashExplain.
  ///
  /// In en, this message translates to:
  /// **'Cash: the whole rent plus the deposit at the office before the handover.'**
  String get cashExplain;

  /// No description provided for @visaExplain.
  ///
  /// In en, this message translates to:
  /// **'Visa in {count} installments: the first installment and the deposit before the handover; the staff records the rest. The app never stores card data.'**
  String visaExplain(int count);

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @noCardNote.
  ///
  /// In en, this message translates to:
  /// **'No payment is made in the app. You pay at the lab office.'**
  String get noCardNote;

  /// No description provided for @rentLabel.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rentLabel;

  /// No description provided for @installmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Installment {number} of {total}'**
  String installmentNumber(int number, int total);

  /// No description provided for @depositRefunded.
  ///
  /// In en, this message translates to:
  /// **'Deposit refunded'**
  String get depositRefunded;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @refundToStudent.
  ///
  /// In en, this message translates to:
  /// **'Refund to the student: {amount}'**
  String refundToStudent(String amount);

  /// No description provided for @extraOwedNote.
  ///
  /// In en, this message translates to:
  /// **'The deposit does not cover everything: {amount} still owed.'**
  String extraOwedNote(String amount);

  /// No description provided for @returnDueSummary.
  ///
  /// In en, this message translates to:
  /// **'Due back on {date}'**
  String returnDueSummary(String date);

  /// No description provided for @settlementTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit settlement'**
  String get settlementTitle;

  /// No description provided for @damageChargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage charge'**
  String get damageChargeLabel;

  /// No description provided for @staffNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff note (optional)'**
  String get staffNoteLabel;

  /// No description provided for @lateFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Late days: {days} × {daily}'**
  String lateFeeLabel(int days, String daily);

  /// No description provided for @unpaidRentNote.
  ///
  /// In en, this message translates to:
  /// **'Unpaid rent installments remain: {amount}. Collect them before closing.'**
  String unpaidRentNote(String amount);

  /// No description provided for @errNotReserved.
  ///
  /// In en, this message translates to:
  /// **'This booking is not waiting for pickup (already handled).'**
  String get errNotReserved;

  /// No description provided for @errNotActive.
  ///
  /// In en, this message translates to:
  /// **'This booking is not an active loan.'**
  String get errNotActive;

  /// No description provided for @errExpired.
  ///
  /// In en, this message translates to:
  /// **'This booking expired because it was not picked up before 21:00 on its first day.'**
  String get errExpired;

  /// No description provided for @errNoUnitFree.
  ///
  /// In en, this message translates to:
  /// **'No unit is free on these days. Choose other days.'**
  String get errNoUnitFree;

  /// No description provided for @errMaxOpen.
  ///
  /// In en, this message translates to:
  /// **'You already have {max} open bookings or loans. Finish one before booking another.'**
  String errMaxOpen(int max);

  /// No description provided for @errHasOverdue.
  ///
  /// In en, this message translates to:
  /// **'You have an overdue loan. Return it before booking again.'**
  String get errHasOverdue;

  /// No description provided for @errStartInPast.
  ///
  /// In en, this message translates to:
  /// **'The pickup day cannot be in the past.'**
  String get errStartInPast;

  /// No description provided for @errStartTooFar.
  ///
  /// In en, this message translates to:
  /// **'You can book at most {days} days ahead.'**
  String errStartTooFar(int days);

  /// No description provided for @errNoDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get errNoDays;

  /// No description provided for @errBadInstallments.
  ///
  /// In en, this message translates to:
  /// **'Too many installments for this rental length.'**
  String get errBadInstallments;

  /// No description provided for @errPaymentNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Record the payment first, then hand over the device.'**
  String get errPaymentNotRecorded;

  /// No description provided for @errWrongModel.
  ///
  /// In en, this message translates to:
  /// **'This device is a different model than the one booked. Hand over a unit of the booked model.'**
  String get errWrongModel;

  /// No description provided for @errUnitBusy.
  ///
  /// In en, this message translates to:
  /// **'This unit is booked by someone else on those days.'**
  String get errUnitBusy;

  /// No description provided for @errUnitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This unit is on loan or in maintenance and cannot be handed over.'**
  String get errUnitUnavailable;

  /// No description provided for @errCannotCancel.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be cancelled.'**
  String get errCannotCancel;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded.'**
  String get paymentRecorded;

  /// No description provided for @scanDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the device'**
  String get scanDeviceTitle;

  /// No description provided for @scanDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the sticker of the device you hand over (reserved: {code}).'**
  String scanDeviceHint(String code);

  /// No description provided for @handoverDone.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get handoverDone;

  /// No description provided for @handoverDoneSwapped.
  ///
  /// In en, this message translates to:
  /// **'The student received unit {code} instead of the reserved one. The booking was updated.'**
  String handoverDoneSwapped(String code);

  /// No description provided for @handoverDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Unit {code} is now on loan to the student.'**
  String handoverDoneBody(String code);

  /// No description provided for @handoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get handoverTitle;

  /// No description provided for @studentLabel.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentLabel;

  /// No description provided for @reservedUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Reserved unit'**
  String get reservedUnitLabel;

  /// No description provided for @step1Payment.
  ///
  /// In en, this message translates to:
  /// **'1. Payment'**
  String get step1Payment;

  /// No description provided for @step2Device.
  ///
  /// In en, this message translates to:
  /// **'2. Device'**
  String get step2Device;

  /// No description provided for @step2Explain.
  ///
  /// In en, this message translates to:
  /// **'Scan the device sticker. It must be the reserved unit or a free unit of the same model.'**
  String get step2Explain;

  /// No description provided for @recordPaymentButton.
  ///
  /// In en, this message translates to:
  /// **'Record payment received ({amount})'**
  String recordPaymentButton(String amount);

  /// No description provided for @scanDeviceButton.
  ///
  /// In en, this message translates to:
  /// **'Scan device and hand over'**
  String get scanDeviceButton;

  /// No description provided for @scanReservationQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanReservationQr;

  /// No description provided for @tabPickups.
  ///
  /// In en, this message translates to:
  /// **'Pickups ({count})'**
  String tabPickups(int count);

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String tabActive(int count);

  /// No description provided for @tabOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue ({count})'**
  String tabOverdue(int count);

  /// No description provided for @noPickups.
  ///
  /// In en, this message translates to:
  /// **'No bookings waiting for pickup.'**
  String get noPickups;

  /// No description provided for @noOverdue.
  ///
  /// In en, this message translates to:
  /// **'No overdue loans.'**
  String get noOverdue;

  /// No description provided for @pickupToday.
  ///
  /// In en, this message translates to:
  /// **'Pickup today'**
  String get pickupToday;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment not recorded yet: {amount} due'**
  String paymentPending(String amount);

  /// No description provided for @recordInstallment.
  ///
  /// In en, this message translates to:
  /// **'Record installment {number} ({amount})'**
  String recordInstallment(int number, String amount);

  /// No description provided for @notifPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up your device today'**
  String get notifPickupTitle;

  /// No description provided for @notifReturnTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Return due tomorrow'**
  String get notifReturnTomorrowTitle;

  /// No description provided for @notifReturnTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Return your device today'**
  String get notifReturnTodayTitle;

  /// No description provided for @notifPickupBody.
  ///
  /// In en, this message translates to:
  /// **'{name}: pick it up at the lab office by {hour}:00 or the booking expires.'**
  String notifPickupBody(String name, int hour);

  /// No description provided for @notifReturnTomorrowBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is due back tomorrow.'**
  String notifReturnTomorrowBody(String name);

  /// No description provided for @notifReturnTodayBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is due back today. Late days are charged.'**
  String notifReturnTodayBody(String name);

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Booking reminders'**
  String get notifChannelName;

  /// No description provided for @whoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get whoAreYou;

  /// No description provided for @iAmStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get iAmStudent;

  /// No description provided for @iAmStudentHint.
  ///
  /// In en, this message translates to:
  /// **'Borrow lab equipment'**
  String get iAmStudentHint;

  /// No description provided for @iAmStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get iAmStaff;

  /// No description provided for @iAmStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the code from the admin'**
  String get iAmStaffHint;

  /// No description provided for @staffLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff sign-in'**
  String get staffLoginTitle;

  /// No description provided for @staffLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name and your 6-digit code.'**
  String get staffLoginHint;

  /// No description provided for @staffCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Login code (6 digits)'**
  String get staffCodeLabel;

  /// No description provided for @staffCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'The login code is not correct.'**
  String get staffCodeWrong;

  /// No description provided for @staffLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get staffLoginAction;

  /// No description provided for @logoutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutAction;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutTitle;

  /// No description provided for @logoutBody.
  ///
  /// In en, this message translates to:
  /// **'You will return to the language screen and sign in again.'**
  String get logoutBody;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @addStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a staff member'**
  String get addStaffTitle;

  /// No description provided for @addStaffAction.
  ///
  /// In en, this message translates to:
  /// **'Add staff'**
  String get addStaffAction;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @memberActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get memberActive;

  /// No description provided for @memberDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get memberDisabled;

  /// No description provided for @addedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String addedOn(String date);

  /// No description provided for @newCodeAction.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCodeAction;

  /// No description provided for @newCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate a new code?'**
  String get newCodeTitle;

  /// No description provided for @newCodeBody.
  ///
  /// In en, this message translates to:
  /// **'The old code of {name} stops working at once and a new one is created.'**
  String newCodeBody(String name);

  /// No description provided for @codeForTitle.
  ///
  /// In en, this message translates to:
  /// **'Code for {name}'**
  String codeForTitle(String name);

  /// No description provided for @codeShownOnce.
  ///
  /// In en, this message translates to:
  /// **'This code is shown only once. Copy it and give it to the person.'**
  String get codeShownOnce;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get codeCopied;

  /// No description provided for @cannotDisableSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot disable yourself.'**
  String get cannotDisableSelf;

  /// No description provided for @noStaffYet.
  ///
  /// In en, this message translates to:
  /// **'No staff members yet.'**
  String get noStaffYet;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get you;

  /// No description provided for @reserveStudentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Reserving is available to students only'**
  String get reserveStudentsOnly;

  /// No description provided for @iAmAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get iAmAdmin;

  /// No description provided for @iAmAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Manage staff and codes'**
  String get iAmAdminHint;

  /// No description provided for @adminLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin sign-in'**
  String get adminLoginTitle;

  /// No description provided for @adminLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name and your admin 6-digit code.'**
  String get adminLoginHint;

  /// No description provided for @adminCodeNotAdmin.
  ///
  /// In en, this message translates to:
  /// **'This code is not for an admin.'**
  String get adminCodeNotAdmin;

  /// No description provided for @staffCodeUseAdmin.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid for staff. If you are an admin, use the Admin option.'**
  String get staffCodeUseAdmin;

  /// No description provided for @shiftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Work shift'**
  String get shiftCardTitle;

  /// No description provided for @startShift.
  ///
  /// In en, this message translates to:
  /// **'Start shift'**
  String get startShift;

  /// No description provided for @endShift.
  ///
  /// In en, this message translates to:
  /// **'End shift'**
  String get endShift;

  /// No description provided for @shiftNone.
  ///
  /// In en, this message translates to:
  /// **'No shift is open.'**
  String get shiftNone;

  /// No description provided for @shiftStarted.
  ///
  /// In en, this message translates to:
  /// **'Shift started.'**
  String get shiftStarted;

  /// No description provided for @shiftEnded.
  ///
  /// In en, this message translates to:
  /// **'Shift ended.'**
  String get shiftEnded;

  /// No description provided for @endShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'End this shift?'**
  String get endShiftTitle;

  /// No description provided for @endShiftBody.
  ///
  /// In en, this message translates to:
  /// **'The end time is recorded now and cannot be changed by you.'**
  String get endShiftBody;

  /// No description provided for @hoursThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Hours this month: {hours}'**
  String hoursThisMonth(String hours);

  /// No description provided for @noShiftsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No shifts this month yet.'**
  String get noShiftsThisMonth;

  /// No description provided for @shiftInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get shiftInProgress;

  /// No description provided for @shiftCorrectedBy.
  ///
  /// In en, this message translates to:
  /// **'Corrected by {name}'**
  String shiftCorrectedBy(String name);

  /// No description provided for @hourlyWageLabel.
  ///
  /// In en, this message translates to:
  /// **'Hourly wage (₪)'**
  String get hourlyWageLabel;

  /// No description provided for @hourlyWageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a wage from 0 to 1000.'**
  String get hourlyWageInvalid;

  /// No description provided for @hourlyWageValue.
  ///
  /// In en, this message translates to:
  /// **'₪ {amount} per hour'**
  String hourlyWageValue(String amount);

  /// No description provided for @hourlyWageNotSet.
  ///
  /// In en, this message translates to:
  /// **'Hourly wage not set'**
  String get hourlyWageNotSet;

  /// No description provided for @editWageAction.
  ///
  /// In en, this message translates to:
  /// **'Hourly wage'**
  String get editWageAction;

  /// No description provided for @wageSaved.
  ///
  /// In en, this message translates to:
  /// **'Wage saved.'**
  String get wageSaved;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @hoursAndPayroll.
  ///
  /// In en, this message translates to:
  /// **'Hours and payroll'**
  String get hoursAndPayroll;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @colEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get colEmployee;

  /// No description provided for @colShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get colShifts;

  /// No description provided for @colHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get colHours;

  /// No description provided for @colWage.
  ///
  /// In en, this message translates to:
  /// **'Wage/h'**
  String get colWage;

  /// No description provided for @colSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get colSalary;

  /// No description provided for @payrollTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get payrollTotal;

  /// No description provided for @noShiftsInMonth.
  ///
  /// In en, this message translates to:
  /// **'No shifts in this month.'**
  String get noShiftsInMonth;

  /// No description provided for @openShiftsNote.
  ///
  /// In en, this message translates to:
  /// **'{count} open shift(s) are not counted until they are closed.'**
  String openShiftsNote(int count);

  /// No description provided for @closeShiftAction.
  ///
  /// In en, this message translates to:
  /// **'Close shift'**
  String get closeShiftAction;

  /// No description provided for @editShiftTimes.
  ///
  /// In en, this message translates to:
  /// **'Correct times'**
  String get editShiftTimes;

  /// No description provided for @shiftStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get shiftStartLabel;

  /// No description provided for @shiftEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get shiftEndLabel;

  /// No description provided for @shiftEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start and not in the future.'**
  String get shiftEndBeforeStart;

  /// No description provided for @shiftCorrected.
  ///
  /// In en, this message translates to:
  /// **'Shift updated.'**
  String get shiftCorrected;

  /// No description provided for @shiftHours.
  ///
  /// In en, this message translates to:
  /// **'{hm} h'**
  String shiftHours(String hm);

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {appName}'**
  String welcomeTo(String appName);

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'{appName} · Kinneret Academic College. Borrow with a QR scan, return with a photo check.'**
  String aboutApp(String appName);

  /// No description provided for @navMyShift.
  ///
  /// In en, this message translates to:
  /// **'My shift'**
  String get navMyShift;

  /// No description provided for @takeBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get takeBreak;

  /// No description provided for @resumeShift.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeShift;

  /// No description provided for @statusWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get statusWorking;

  /// No description provided for @statusOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get statusOnBreak;

  /// No description provided for @breakStarted.
  ///
  /// In en, this message translates to:
  /// **'Break started.'**
  String get breakStarted;

  /// No description provided for @breakEnded.
  ///
  /// In en, this message translates to:
  /// **'Back to work.'**
  String get breakEnded;

  /// No description provided for @breakDuration.
  ///
  /// In en, this message translates to:
  /// **'Break: {hm}'**
  String breakDuration(String hm);

  /// No description provided for @shiftsCount.
  ///
  /// In en, this message translates to:
  /// **'Shifts: {count}'**
  String shiftsCount(int count);

  /// No description provided for @workTasks.
  ///
  /// In en, this message translates to:
  /// **'Work tasks'**
  String get workTasks;

  /// No description provided for @myShiftsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'My shifts this month'**
  String get myShiftsThisMonth;

  /// No description provided for @pickupsAndReturns.
  ///
  /// In en, this message translates to:
  /// **'Pickups and returns'**
  String get pickupsAndReturns;

  /// No description provided for @removeStaffAction.
  ///
  /// In en, this message translates to:
  /// **'Remove staff'**
  String get removeStaffAction;

  /// No description provided for @removeStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this person?'**
  String get removeStaffTitle;

  /// No description provided for @removeStaffBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to remove {name}? They will not be able to sign in any more.'**
  String removeStaffBody(String name);

  /// No description provided for @staffRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed.'**
  String staffRemoved(String name);

  /// No description provided for @accessLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Access removed'**
  String get accessLostTitle;

  /// No description provided for @accessLostBody.
  ///
  /// In en, this message translates to:
  /// **'Your access was removed or disabled by the admin. You will be signed out.'**
  String get accessLostBody;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking basket'**
  String get cartTitle;

  /// No description provided for @cartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Booking basket, {count} devices'**
  String cartTooltip(int count);

  /// No description provided for @cartAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add to basket'**
  String get cartAddAction;

  /// No description provided for @cartAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to the basket'**
  String get cartAdded;

  /// No description provided for @cartFullNote.
  ///
  /// In en, this message translates to:
  /// **'The basket holds up to {max} devices.'**
  String cartFullNote(int max);

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your basket is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Open a device page and tap \"Add to basket\" to book several devices at once.'**
  String get cartEmptyHint;

  /// No description provided for @cartSameDatesNote.
  ///
  /// In en, this message translates to:
  /// **'One pickup day and one duration apply to all devices.'**
  String get cartSameDatesNote;

  /// No description provided for @cartDevicesHeading.
  ///
  /// In en, this message translates to:
  /// **'Devices ({count})'**
  String cartDevicesHeading(int count);

  /// No description provided for @cartAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available on these dates'**
  String get cartAvailable;

  /// No description provided for @cartUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on these dates'**
  String get cartUnavailable;

  /// No description provided for @cartRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from basket'**
  String get cartRemoveTooltip;

  /// No description provided for @cartDeviceCost.
  ///
  /// In en, this message translates to:
  /// **'Rent {rent} · deposit {deposit}'**
  String cartDeviceCost(String rent, String deposit);

  /// No description provided for @cartNoPrice.
  ///
  /// In en, this message translates to:
  /// **'This device has no price yet; remove it to continue.'**
  String get cartNoPrice;

  /// No description provided for @cartTotalRent.
  ///
  /// In en, this message translates to:
  /// **'Total rent'**
  String get cartTotalRent;

  /// No description provided for @cartTotalDeposit.
  ///
  /// In en, this message translates to:
  /// **'Total deposit (20%)'**
  String get cartTotalDeposit;

  /// No description provided for @cartGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get cartGrandTotal;

  /// No description provided for @cartConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking of {count} devices'**
  String cartConfirmAction(int count);

  /// No description provided for @cartBlockedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Remove the red device or change the dates to continue.'**
  String get cartBlockedUnavailable;

  /// No description provided for @cartBlockedLimit.
  ///
  /// In en, this message translates to:
  /// **'You have {open} open bookings. With {items} devices in the basket you would pass the limit of {max}. Remove devices or finish a booking first.'**
  String cartBlockedLimit(int open, int items, int max);

  /// No description provided for @groupBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Group booking'**
  String get groupBookingTitle;

  /// No description provided for @groupBookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get groupBookingConfirmed;

  /// No description provided for @groupDevicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String groupDevicesCount(int count);

  /// No description provided for @groupBadge.
  ///
  /// In en, this message translates to:
  /// **'Group booking · {count} devices'**
  String groupBadge(int count);

  /// No description provided for @groupQrNote.
  ///
  /// In en, this message translates to:
  /// **'One QR code for all devices. Show it at the office.'**
  String get groupQrNote;

  /// No description provided for @groupTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total of all devices'**
  String get groupTotalLabel;

  /// No description provided for @groupPaymentsHeading.
  ///
  /// In en, this message translates to:
  /// **'Payment for all devices'**
  String get groupPaymentsHeading;

  /// No description provided for @groupHandoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Group handover'**
  String get groupHandoverTitle;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'No bookings found for this group code.'**
  String get groupNotFound;

  /// No description provided for @groupRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment for all devices ({amount})'**
  String groupRecordPayment(String amount);

  /// No description provided for @groupScanStep.
  ///
  /// In en, this message translates to:
  /// **'Scan the sticker of each device'**
  String get groupScanStep;

  /// No description provided for @groupScanStepExplain.
  ///
  /// In en, this message translates to:
  /// **'Scan one device at a time. When all are scanned, hand them over together.'**
  String get groupScanStepExplain;

  /// No description provided for @groupScanDevice.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get groupScanDevice;

  /// No description provided for @groupScannedUnit.
  ///
  /// In en, this message translates to:
  /// **'Scanned: {unit}'**
  String groupScannedUnit(String unit);

  /// No description provided for @groupHandOverAll.
  ///
  /// In en, this message translates to:
  /// **'Hand over all {count} devices'**
  String groupHandOverAll(int count);

  /// No description provided for @groupHandoverDone.
  ///
  /// In en, this message translates to:
  /// **'All devices handed over'**
  String get groupHandoverDone;

  /// No description provided for @groupHandoverDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{count} devices were handed over together.'**
  String groupHandoverDoneBody(int count);

  /// No description provided for @errTooManyInGroup.
  ///
  /// In en, this message translates to:
  /// **'A basket holds between 1 and 3 devices.'**
  String get errTooManyInGroup;

  /// No description provided for @errDuplicateUnit.
  ///
  /// In en, this message translates to:
  /// **'The same device was scanned twice. Scan each device once.'**
  String get errDuplicateUnit;

  /// No description provided for @groupReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Group return'**
  String get groupReturnTitle;

  /// No description provided for @groupReturnHint.
  ///
  /// In en, this message translates to:
  /// **'Receive each device back one by one: tap a device.'**
  String get groupReturnHint;

  /// No description provided for @favTooltipAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favTooltipAdd;

  /// No description provided for @favTooltipRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favTooltipRemove;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmpty;

  /// No description provided for @favoritesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a device to keep it here.'**
  String get favoritesEmptyHint;

  /// No description provided for @favoritesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} favorites'**
  String favoritesCount(int count, int max);

  /// No description provided for @favAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} available now'**
  String favAvailableNow(int free, int total);

  /// No description provided for @favNotifySwitch.
  ///
  /// In en, this message translates to:
  /// **'Notify me when available'**
  String get favNotifySwitch;

  /// No description provided for @favNotifyNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a notification when it\'s available.'**
  String get favNotifyNote;

  /// No description provided for @favLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {max} favorites. Remove one first.'**
  String favLimitReached(int max);

  /// No description provided for @favAvailableBanner.
  ///
  /// In en, this message translates to:
  /// **'{model} is available now'**
  String favAvailableBanner(String model);

  /// No description provided for @notifAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Now available'**
  String get notifAvailableTitle;

  /// No description provided for @notifAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'{model} is available now. Tap to open it.'**
  String notifAvailableBody(String model);

  /// No description provided for @notifPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notifPermTitle;

  /// No description provided for @notifPermBody.
  ///
  /// In en, this message translates to:
  /// **'To get a notification when a device becomes available, allow notifications for this app in the phone settings. Without it you still see a bar on the home screen when you open the app.'**
  String get notifPermBody;

  /// No description provided for @notifOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notifOpenSettings;

  /// No description provided for @chatWithStaff.
  ///
  /// In en, this message translates to:
  /// **'Chat with staff'**
  String get chatWithStaff;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get chatEmpty;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get chatHint;

  /// No description provided for @chatCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String chatCounter(int count, int max);

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatAttachBooking.
  ///
  /// In en, this message translates to:
  /// **'Attach a booking'**
  String get chatAttachBooking;

  /// No description provided for @chatAttachedBooking.
  ///
  /// In en, this message translates to:
  /// **'A booking is attached'**
  String get chatAttachedBooking;

  /// No description provided for @chatRemoveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove the attachment'**
  String get chatRemoveAttachment;

  /// No description provided for @chatPickBooking.
  ///
  /// In en, this message translates to:
  /// **'Choose a booking'**
  String get chatPickBooking;

  /// No description provided for @chatNoBookings.
  ///
  /// In en, this message translates to:
  /// **'You have no bookings yet.'**
  String get chatNoBookings;

  /// No description provided for @chatBookingChip.
  ///
  /// In en, this message translates to:
  /// **'Booking: {model} · {range}'**
  String chatBookingChip(String model, String range);

  /// No description provided for @chatBookingLoading.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get chatBookingLoading;

  /// No description provided for @chatEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Write a message first.'**
  String get chatEmptyError;

  /// No description provided for @chatTooLong.
  ///
  /// In en, this message translates to:
  /// **'A message can have up to {max} characters.'**
  String chatTooLong(int max);

  /// No description provided for @chatTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chat with staff, {count} unread'**
  String chatTooltip(int count);

  /// No description provided for @chatInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Message inbox'**
  String get chatInboxTitle;

  /// No description provided for @chatInboxUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String chatInboxUnread(int count);

  /// No description provided for @chatInboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations here.'**
  String get chatInboxEmpty;

  /// No description provided for @chatFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String chatFilterOpen(int count);

  /// No description provided for @chatFilterResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved ({count})'**
  String chatFilterResolved(int count);

  /// No description provided for @chatMarkResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark as resolved'**
  String get chatMarkResolved;

  /// No description provided for @chatReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get chatReopen;

  /// No description provided for @chatResolvedNote.
  ///
  /// In en, this message translates to:
  /// **'Marked as resolved. A new message from the student opens it again.'**
  String get chatResolvedNote;

  /// No description provided for @chatStudentInfo.
  ///
  /// In en, this message translates to:
  /// **'Student: {name}'**
  String chatStudentInfo(String name);

  /// No description provided for @chatOpenBookings.
  ///
  /// In en, this message translates to:
  /// **'{count} open bookings'**
  String chatOpenBookings(int count);

  /// No description provided for @chatNotifTitleStaff.
  ///
  /// In en, this message translates to:
  /// **'New message from {name}'**
  String chatNotifTitleStaff(String name);

  /// No description provided for @chatNotifTitleStudent.
  ///
  /// In en, this message translates to:
  /// **'New reply from the staff'**
  String get chatNotifTitleStudent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
