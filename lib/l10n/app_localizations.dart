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

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LabAI Tracker'**
  String get appTitle;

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

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'LabAI Tracker · Kinneret Academic College. Borrow with a QR scan, return with a photo check.'**
  String get aboutApp;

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

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to LabAI Tracker'**
  String get welcomeTitle;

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
