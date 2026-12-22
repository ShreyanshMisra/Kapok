import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'1.0.0'**
  String get appVersion;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @teamLeader.
  ///
  /// In en, this message translates to:
  /// **'Team Leader'**
  String get teamLeader;

  /// No description provided for @teamMember.
  ///
  /// In en, this message translates to:
  /// **'Team Member'**
  String get teamMember;

  /// No description provided for @medical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get medical;

  /// No description provided for @engineering.
  ///
  /// In en, this message translates to:
  /// **'Engineering'**
  String get engineering;

  /// No description provided for @carpentry.
  ///
  /// In en, this message translates to:
  /// **'Carpentry'**
  String get carpentry;

  /// No description provided for @plumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get plumbing;

  /// No description provided for @construction.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get construction;

  /// No description provided for @electrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get electrical;

  /// No description provided for @supplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get supplies;

  /// No description provided for @transportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get transportation;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teams;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @taskName.
  ///
  /// In en, this message translates to:
  /// **'Task Name'**
  String get taskName;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'Task Description'**
  String get taskDescription;

  /// No description provided for @taskSeverity.
  ///
  /// In en, this message translates to:
  /// **'Task Severity'**
  String get taskSeverity;

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task Completed'**
  String get taskCompleted;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned To'**
  String get assignedTo;

  /// No description provided for @teamName.
  ///
  /// In en, this message translates to:
  /// **'Team Name'**
  String get teamName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasks;

  /// No description provided for @teamTasks.
  ///
  /// In en, this message translates to:
  /// **'Team Tasks'**
  String get teamTasks;

  /// No description provided for @allTasks.
  ///
  /// In en, this message translates to:
  /// **'All Tasks'**
  String get allTasks;

  /// No description provided for @noTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No Tasks Yet'**
  String get noTasksYet;

  /// No description provided for @createYourFirstTaskToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Create your first task to get started with disaster response coordination'**
  String get createYourFirstTaskToGetStarted;

  /// No description provided for @errorLoadingTasks.
  ///
  /// In en, this message translates to:
  /// **'Error Loading Tasks'**
  String get errorLoadingTasks;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @assignedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedToLabel;

  /// No description provided for @assignedToNone.
  ///
  /// In en, this message translates to:
  /// **'Assigned to none'**
  String get assignedToNone;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks...'**
  String get searchTasks;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get allStatuses;

  /// No description provided for @allPriorities.
  ///
  /// In en, this message translates to:
  /// **'All Priorities'**
  String get allPriorities;

  /// No description provided for @unassignedTasks.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedTasks;

  /// No description provided for @deletedUser.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get deletedUser;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// No description provided for @filterByPriority.
  ///
  /// In en, this message translates to:
  /// **'Filter by Priority'**
  String get filterByPriority;

  /// No description provided for @filterByAssignment.
  ///
  /// In en, this message translates to:
  /// **'Filter by Assignment'**
  String get filterByAssignment;

  /// No description provided for @noTasksMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No Tasks Match Filters'**
  String get noTasksMatchFilters;

  /// No description provided for @tryAdjustingFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters to see more results'**
  String get tryAdjustingFilters;

  /// No description provided for @taskCategory.
  ///
  /// In en, this message translates to:
  /// **'Task Category'**
  String get taskCategory;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @filterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by Category'**
  String get filterByCategory;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @pastDay.
  ///
  /// In en, this message translates to:
  /// **'Past Day'**
  String get pastDay;

  /// No description provided for @pastWeek.
  ///
  /// In en, this message translates to:
  /// **'Past Week'**
  String get pastWeek;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsNoMatch;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get validationNameTooShort;

  /// No description provided for @validationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be less than 50 characters'**
  String get validationNameTooLong;

  /// No description provided for @validationTeamCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Team code is required'**
  String get validationTeamCodeRequired;

  /// No description provided for @validationTeamCodeTooShort.
  ///
  /// In en, this message translates to:
  /// **'Team code must be at least 4 characters'**
  String get validationTeamCodeTooShort;

  /// No description provided for @validationTeamCodeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Team code must be less than 20 characters'**
  String get validationTeamCodeTooLong;

  /// No description provided for @validationTeamCodeAlphanumeric.
  ///
  /// In en, this message translates to:
  /// **'Team code can only contain letters and numbers'**
  String get validationTeamCodeAlphanumeric;

  /// No description provided for @validationTeamNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Team name is required'**
  String get validationTeamNameRequired;

  /// No description provided for @validationTeamNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Team name must be at least 3 characters'**
  String get validationTeamNameTooShort;

  /// No description provided for @validationTeamNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Team name must be less than 50 characters'**
  String get validationTeamNameTooLong;

  /// No description provided for @validationTaskNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Task name is required'**
  String get validationTaskNameRequired;

  /// No description provided for @validationTaskNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Task name must be at least 3 characters'**
  String get validationTaskNameTooShort;

  /// No description provided for @validationTaskNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Task name must be less than 100 characters'**
  String get validationTaskNameTooLong;

  /// No description provided for @validationTaskDescTooLong.
  ///
  /// In en, this message translates to:
  /// **'Description must be less than 500 characters'**
  String get validationTaskDescTooLong;

  /// No description provided for @validationFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationFieldRequired;

  /// No description provided for @oneStar.
  ///
  /// In en, this message translates to:
  /// **'1 Star'**
  String get oneStar;

  /// No description provided for @twoStars.
  ///
  /// In en, this message translates to:
  /// **'2 Stars'**
  String get twoStars;

  /// No description provided for @threeStars.
  ///
  /// In en, this message translates to:
  /// **'3 Stars'**
  String get threeStars;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @severity1.
  ///
  /// In en, this message translates to:
  /// **'Low (1)'**
  String get severity1;

  /// No description provided for @severity2.
  ///
  /// In en, this message translates to:
  /// **'Low-Medium (2)'**
  String get severity2;

  /// No description provided for @severity3.
  ///
  /// In en, this message translates to:
  /// **'Medium (3)'**
  String get severity3;

  /// No description provided for @severity4.
  ///
  /// In en, this message translates to:
  /// **'High (4)'**
  String get severity4;

  /// No description provided for @severity5.
  ///
  /// In en, this message translates to:
  /// **'Critical (5)'**
  String get severity5;

  /// No description provided for @createTeam.
  ///
  /// In en, this message translates to:
  /// **'Create Team'**
  String get createTeam;

  /// No description provided for @joinTeam.
  ///
  /// In en, this message translates to:
  /// **'Join Team'**
  String get joinTeam;

  /// No description provided for @teamCode.
  ///
  /// In en, this message translates to:
  /// **'Team Code'**
  String get teamCode;

  /// No description provided for @teamMembers.
  ///
  /// In en, this message translates to:
  /// **'Team Members'**
  String get teamMembers;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get removeMember;

  /// No description provided for @closeTeam.
  ///
  /// In en, this message translates to:
  /// **'Close Team'**
  String get closeTeam;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Location'**
  String get searchLocation;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @profession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get profession;

  /// No description provided for @changeProfession.
  ///
  /// In en, this message translates to:
  /// **'Change profession'**
  String get changeProfession;

  /// No description provided for @changeProfessionFor.
  ///
  /// In en, this message translates to:
  /// **'Change profession for {name}'**
  String changeProfessionFor(String name);

  /// No description provided for @professionChangedTo.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s profession changed to {profession}'**
  String professionChangedTo(String name, String profession);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @locationServices.
  ///
  /// In en, this message translates to:
  /// **'Location Services'**
  String get locationServices;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// No description provided for @cachedLocallyKB.
  ///
  /// In en, this message translates to:
  /// **'~{kb} KB cached locally'**
  String cachedLocallyKB(int kb);

  /// No description provided for @unsyncedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsynced changes'**
  String get unsyncedChangesTitle;

  /// No description provided for @unsyncedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have {count} change(s) that haven\'t been uploaded yet. Signing out will permanently discard them. To keep them, connect to the internet and wait for syncing to finish before signing out.'**
  String unsyncedChangesMessage(int count);

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersionLabel;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @selectTheme.
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @allowAppToAccessYourLocationForTaskMapping.
  ///
  /// In en, this message translates to:
  /// **'Allow app to access your location for task mapping'**
  String get allowAppToAccessYourLocationForTaskMapping;

  /// No description provided for @cacheClearedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get cacheClearedSuccessfully;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline — changes will sync when connected'**
  String get offlineBanner;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get syncError;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get lastSynced;

  /// No description provided for @statusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status History'**
  String get statusHistory;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @confirmSignOut.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get confirmSignOut;

  /// No description provided for @confirmCloseTeam.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close this team?'**
  String get confirmCloseTeam;

  /// No description provided for @confirmRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this member?'**
  String get confirmRemoveMember;

  /// No description provided for @viewTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'View Terms of Service'**
  String get viewTermsOfService;

  /// No description provided for @iAgree.
  ///
  /// In en, this message translates to:
  /// **'I Agree'**
  String get iAgree;

  /// No description provided for @pleaseReadAndAgreeToTheFollowingTerms.
  ///
  /// In en, this message translates to:
  /// **'Please read and agree to the following terms:'**
  String get pleaseReadAndAgreeToTheFollowingTerms;

  /// No description provided for @iHaveReadAndAgreeToTheTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the Terms of Service'**
  String get iHaveReadAndAgreeToTheTermsOfService;

  /// No description provided for @pleaseAgreeToTheTermsOfServiceToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms of Service to continue.'**
  String get pleaseAgreeToTheTermsOfServiceToContinue;

  /// No description provided for @termsOfServiceAccepted.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service accepted'**
  String get termsOfServiceAccepted;

  /// No description provided for @taskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task updated successfully'**
  String get taskUpdated;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted successfully'**
  String get taskDeleted;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionDenied;

  /// No description provided for @taskNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get taskNotFound;

  /// No description provided for @teamNotFound.
  ///
  /// In en, this message translates to:
  /// **'Team not found'**
  String get teamNotFound;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAnAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @userNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'User not authenticated'**
  String get userNotAuthenticated;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInformation;

  /// No description provided for @teamId.
  ///
  /// In en, this message translates to:
  /// **'Team ID'**
  String get teamId;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @ourMissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Kapok is designed to help coordinate volunteers for disaster response efforts. The app enables teams to work together efficiently during crisis situations by providing real-time task management, team coordination, and location-based services.'**
  String get ourMissionDescription;

  /// No description provided for @keyFeatures.
  ///
  /// In en, this message translates to:
  /// **'Key Features'**
  String get keyFeatures;

  /// No description provided for @keyFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'• Real-time task management and assignment\n• Team creation and member coordination\n• Location-based task mapping\n• Offline-first functionality for remote areas\n• Bilingual support (English and Spanish)\n• Role-based access control\n• Secure authentication and encrypted data transfer'**
  String get keyFeaturesDescription;

  /// No description provided for @technology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get technology;

  /// No description provided for @technologyDescription.
  ///
  /// In en, this message translates to:
  /// **'Kapok is built using mobile technologies including Flutter for cross-platform development, Firebase for backend services, and Mapbox for location services. The app is designed to work even in areas with limited Internet connectivity.'**
  String get technologyDescription;

  /// No description provided for @builtWithLove.
  ///
  /// In en, this message translates to:
  /// **'Built with ❤️ for disaster response coordination.'**
  String get builtWithLove;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @legalDescription.
  ///
  /// In en, this message translates to:
  /// **'© 2026 A Fair Resolution, LLC. All rights reserved. Kapok is owned by A Fair Resolution, LLC. Kapok is designed to assist in disaster response coordination. Users are responsible for their data and usage of the app and should comply with all applicable laws.'**
  String get legalDescription;

  /// No description provided for @acknowledgements.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements'**
  String get acknowledgements;

  /// No description provided for @acknowledgementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The people who made Kapok possible'**
  String get acknowledgementsSubtitle;

  /// No description provided for @acknowledgementsIntro.
  ///
  /// In en, this message translates to:
  /// **'Thank you to all who inspired and assisted in the creation of Kapok: multidisciplinary and multilingual volunteers from many nations: software developers, RNs, online dispute resolution experts, attorneys, and hurricane survivor family members. Inspired by the dedication and resilience of first responders and survivors, we seek to harness technology to assist in disaster prevention and response.'**
  String get acknowledgementsIntro;

  /// No description provided for @acknowledgementsProjectLeaders.
  ///
  /// In en, this message translates to:
  /// **'Project Leaders'**
  String get acknowledgementsProjectLeaders;

  /// No description provided for @acknowledgementsProjectLeadersNames.
  ///
  /// In en, this message translates to:
  /// **'Leah Wing\nNatasha Sustache'**
  String get acknowledgementsProjectLeadersNames;

  /// No description provided for @acknowledgementsInspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get acknowledgementsInspiration;

  /// No description provided for @acknowledgementsInspirationNames.
  ///
  /// In en, this message translates to:
  /// **'Natasha S.\nJustin J.\nRuth S.\nRoxanna G.\nKerry G.\nEleanor G.\nMelina A.\nOther disaster medical responders'**
  String get acknowledgementsInspirationNames;

  /// No description provided for @acknowledgementsThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get acknowledgementsThankYou;

  /// No description provided for @acknowledgementsThankYouNames.
  ///
  /// In en, this message translates to:
  /// **'Brian R.\nSiddartha S.\nNishant A.\nAparimit C.\nShreyansh M.\nBrian N.\nFuming Z.\nLimbani C.\nAdhiraj C.\nAdvait G.'**
  String get acknowledgementsThankYouNames;

  /// No description provided for @acknowledgementsThanksAlsoTo.
  ///
  /// In en, this message translates to:
  /// **'Thanks also to'**
  String get acknowledgementsThanksAlsoTo;

  /// No description provided for @acknowledgementsThanksAlsoToNames.
  ///
  /// In en, this message translates to:
  /// **'Shriya S.\nNitya V.\nJonathan Z.\nKiran B. K.\nNgoc D. N.\nDia S.\nKhushi R.\nAastha A.\nArushi A.\nKhushii S.\nEric W.\nPaul D.\nKevin L.\nYona V.-A.\nSuryam G.\nShobhit M.\nEmmet H.\nBhargavi P.\nAtharva S.\nAhmed K.\nThuy N.\nAtonbara D.-K.\nNigel P.\nBryan C.\nGaurav S.\nTejovrash A.\nMethasith R.\nYasmeen M.\nBrijesh V.\nMena I.\nLuke T.\nAndrew T.\nAlbi M.\nNihar K.\nRishi P.\nPrasad A.\nSelena L.\nPhoebe L.\nRishab M.\nKhang N.\nAnh T.\nSnigdha T.\nYusef W.\nIan D’S.\nSapna P.\nShreya M.\nSarah W.\nEzinne O.\nDarrell M.\nEmma W.\nSha B.\nKhanh T. T. D.-M.\nChristopher G.\nJose A. O.\nJanet M.\nVikki R.\nCrystal P.\nVal N.\nChris D.\nSasha R.\nAshley W.\nJessica R.\nNoe H.\nA Fair Resolution, LLC'**
  String get acknowledgementsThanksAlsoToNames;

  /// No description provided for @doNotEnterPersonalNamesNote.
  ///
  /// In en, this message translates to:
  /// **'Do not enter any person\'s name in the task.'**
  String get doNotEnterPersonalNamesNote;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @legalDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'This document is a draft pending final legal review. Placeholders in square brackets will be filled in before public release.'**
  String get legalDraftNotice;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountWarningTitle;

  /// No description provided for @deleteAccountWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your profile and signs you out. Tasks you created or were assigned to will be kept for your team but anonymized (your name is replaced with \"deleted_user\"). This cannot be undone.'**
  String get deleteAccountWarningBody;

  /// No description provided for @deleteAccountConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteAccountConfirmPrompt;

  /// No description provided for @deleteAccountConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteAccountConfirmWord;

  /// No description provided for @deleteAccountPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm it\'s you'**
  String get deleteAccountPasswordPrompt;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountSuccess;

  /// No description provided for @accountRoleSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Team leaders can create and manage teams'**
  String get accountRoleSwitchSubtitle;

  /// No description provided for @changeRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Change your role?'**
  String get changeRoleTitle;

  /// No description provided for @changeRoleToLeaderBody.
  ///
  /// In en, this message translates to:
  /// **'As a team leader you can create teams and manage their members and tasks. You can switch back at any time.'**
  String get changeRoleToLeaderBody;

  /// No description provided for @changeRoleToMemberBody.
  ///
  /// In en, this message translates to:
  /// **'As a team member you will no longer be able to create or manage teams. If you lead an active team, transfer leadership first.'**
  String get changeRoleToMemberBody;

  /// No description provided for @changeRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRoleConfirm;

  /// No description provided for @roleChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Your role is now {role}.'**
  String roleChangedTo(String role);

  /// No description provided for @kapokIcon.
  ///
  /// In en, this message translates to:
  /// **'Kapok Icon'**
  String get kapokIcon;

  /// No description provided for @kapokIconDescription.
  ///
  /// In en, this message translates to:
  /// **'Inspiration: The Living Tree\n\nAt the heart of the design is a majestic kapok tree, its sprawling canopy symbolizing the robust network of individuals united in a mission of disaster response. Every leaf and branch represents the vital links between team members, emphasizing collaboration, rapid response, and the collective strength that drives Kapok\'s initiative forward.'**
  String get kapokIconDescription;

  /// No description provided for @diggingDeeperTechRoots.
  ///
  /// In en, this message translates to:
  /// **'Digging Deeper: Tech Roots'**
  String get diggingDeeperTechRoots;

  /// No description provided for @diggingDeeperTechRootsDescription.
  ///
  /// In en, this message translates to:
  /// **'Beneath the tree, an intricate network of roots unfolds like a circuit board, illustrating that the foundation of Kapok\'s operation is deeply embedded in advanced technology. This creative fusion of natural form and technical precision speaks to the modern, adaptive strategies the team employs in the face of adversity. The Kapok app was made for you.'**
  String get diggingDeeperTechRootsDescription;

  /// No description provided for @myTeams.
  ///
  /// In en, this message translates to:
  /// **'My Teams'**
  String get myTeams;

  /// No description provided for @errorLoadingTeams.
  ///
  /// In en, this message translates to:
  /// **'Error loading teams'**
  String get errorLoadingTeams;

  /// No description provided for @createNewTask.
  ///
  /// In en, this message translates to:
  /// **'Create New Task'**
  String get createNewTask;

  /// No description provided for @enterTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter task title'**
  String get enterTaskTitle;

  /// No description provided for @markAsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get markAsCompleted;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noTeamsYet.
  ///
  /// In en, this message translates to:
  /// **'No Teams Yet'**
  String get noTeamsYet;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'member'**
  String get member;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get members;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @joinAnExistingTeamOrCreateANewOneToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Join an existing team or create a new one to get started with disaster response coordination.'**
  String get joinAnExistingTeamOrCreateANewOneToGetStarted;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get taskTitle;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @assignedToOptional.
  ///
  /// In en, this message translates to:
  /// **'Assigned To (Optional)'**
  String get assignedToOptional;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPassword;

  /// No description provided for @resetPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you a link to reset your password.'**
  String get resetPasswordDescription;

  /// No description provided for @resetPasswordEmailSentDescription.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a password reset link to your email address. Please check your inbox and follow the instructions to reset your password.'**
  String get resetPasswordEmailSentDescription;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @sendResetEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Email'**
  String get sendResetEmail;

  /// No description provided for @emailSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Email Sent Successfully!'**
  String get emailSentSuccessfully;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @resetPasswordHelpText.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t receive an email within a few minutes, check your spam folder or try again.'**
  String get resetPasswordHelpText;

  /// No description provided for @passwordResetEmailSentTo.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent to {email}'**
  String passwordResetEmailSentTo(String email);

  /// No description provided for @byCreatingAnAccountYouAgreeToOurTermsOfServiceAndPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to our Terms of Service and Privacy Policy.'**
  String get byCreatingAnAccountYouAgreeToOurTermsOfServiceAndPrivacyPolicy;

  /// No description provided for @createNewTeam.
  ///
  /// In en, this message translates to:
  /// **'Create New Team'**
  String get createNewTeam;

  /// No description provided for @enterTeamName.
  ///
  /// In en, this message translates to:
  /// **'Enter team name'**
  String get enterTeamName;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptional;

  /// No description provided for @briefDescriptionOfTheTeamsPurpose.
  ///
  /// In en, this message translates to:
  /// **'Brief description of the team\'s purpose'**
  String get briefDescriptionOfTheTeamsPurpose;

  /// No description provided for @teamLeaderBenefits.
  ///
  /// In en, this message translates to:
  /// **'Team Leader Functionalities'**
  String get teamLeaderBenefits;

  /// No description provided for @teamLeaderBenefitsDescription.
  ///
  /// In en, this message translates to:
  /// **'• Generate team codes for members to join\n• View and manage all team tasks\n• Assign tasks to team members\n• Edit task priorities and completion status\n• Manage team members'**
  String get teamLeaderBenefitsDescription;

  /// No description provided for @youMustBeLoggedInToCreateTeams.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to create teams'**
  String get youMustBeLoggedInToCreateTeams;

  /// No description provided for @joinATeam.
  ///
  /// In en, this message translates to:
  /// **'Join a Team'**
  String get joinATeam;

  /// No description provided for @enterTheTeamCodeProvidedByYourTeamLeader.
  ///
  /// In en, this message translates to:
  /// **'Enter the team code provided by your team leader'**
  String get enterTheTeamCodeProvidedByYourTeamLeader;

  /// No description provided for @enter6CharacterTeamCode.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-character team code'**
  String get enter6CharacterTeamCode;

  /// No description provided for @pleaseEnterATeamCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a team code'**
  String get pleaseEnterATeamCode;

  /// No description provided for @teamCodeMustBe6Characters.
  ///
  /// In en, this message translates to:
  /// **'Team code must be 6 characters'**
  String get teamCodeMustBe6Characters;

  /// No description provided for @howToGetATeamCode.
  ///
  /// In en, this message translates to:
  /// **'How to get a team code'**
  String get howToGetATeamCode;

  /// No description provided for @howToGetATeamCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask your team leader to provide you with a 6-character team code. This code allows you to join their team and participate in disaster response coordination.'**
  String get howToGetATeamCodeDescription;

  /// No description provided for @youMustBeLoggedInToJoinTeams.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to join teams'**
  String get youMustBeLoggedInToJoinTeams;

  /// No description provided for @successfullyJoinedTeam.
  ///
  /// In en, this message translates to:
  /// **'Successfully joined team \"{teamName}\"!'**
  String successfullyJoinedTeam(String teamName);

  /// No description provided for @taskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetails;

  /// No description provided for @openTask.
  ///
  /// In en, this message translates to:
  /// **'Open Task'**
  String get openTask;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @editTeam.
  ///
  /// In en, this message translates to:
  /// **'Edit Team'**
  String get editTeam;

  /// No description provided for @leaveTeam.
  ///
  /// In en, this message translates to:
  /// **'Leave Team'**
  String get leaveTeam;

  /// No description provided for @teamCodeCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Team code copied to clipboard'**
  String get teamCodeCopiedToClipboard;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @makeTeamLeader.
  ///
  /// In en, this message translates to:
  /// **'Make Team Leader'**
  String get makeTeamLeader;

  /// No description provided for @transferLeadership.
  ///
  /// In en, this message translates to:
  /// **'Transfer Leadership'**
  String get transferLeadership;

  /// No description provided for @confirmTransferLeadership.
  ///
  /// In en, this message translates to:
  /// **'Transfer leadership to this member? You will remain a member but will no longer be the leader.'**
  String get confirmTransferLeadership;

  /// No description provided for @transferLeadershipSuccess.
  ///
  /// In en, this message translates to:
  /// **'Leadership transferred successfully'**
  String get transferLeadershipSuccess;

  /// No description provided for @transferLeadershipDiscoverHintEligible.
  ///
  /// In en, this message translates to:
  /// **'Transfer leadership: open the ⋮ menu above, or expand a member below who has a Team Leader account.'**
  String get transferLeadershipDiscoverHintEligible;

  /// No description provided for @transferLeadershipNoEligibleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Transfer leadership only works for members who signed up with the Team Leader account type. Team Member accounts cannot become team leader yet. Invite someone who uses Team Leader, or ask a member to create a Team Leader account and rejoin.'**
  String get transferLeadershipNoEligibleExplanation;

  /// No description provided for @transferLeadershipMemberNotEligibleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot receive leadership — Team Leader account required'**
  String get transferLeadershipMemberNotEligibleSubtitle;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @viewTeam.
  ///
  /// In en, this message translates to:
  /// **'View Team'**
  String get viewTeam;

  /// No description provided for @deleteTeam.
  ///
  /// In en, this message translates to:
  /// **'Delete Team'**
  String get deleteTeam;

  /// No description provided for @viewAllTeams.
  ///
  /// In en, this message translates to:
  /// **'View All Teams'**
  String get viewAllTeams;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @editOwnTasks.
  ///
  /// In en, this message translates to:
  /// **'Edit Own Tasks'**
  String get editOwnTasks;

  /// No description provided for @editAllTasks.
  ///
  /// In en, this message translates to:
  /// **'Edit All Tasks'**
  String get editAllTasks;

  /// No description provided for @yourRole.
  ///
  /// In en, this message translates to:
  /// **'Your Role'**
  String get yourRole;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @coordinatesValue.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {coords}'**
  String coordinatesValue(String coords);

  /// No description provided for @highPriority.
  ///
  /// In en, this message translates to:
  /// **'High Priority'**
  String get highPriority;

  /// No description provided for @mediumPriority.
  ///
  /// In en, this message translates to:
  /// **'Medium Priority'**
  String get mediumPriority;

  /// No description provided for @lowPriority.
  ///
  /// In en, this message translates to:
  /// **'Low Priority'**
  String get lowPriority;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @pendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String pendingCount(String count);

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// No description provided for @pageNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'The page you are looking for does not exist.'**
  String get pageNotFoundDescription;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get goHome;

  /// No description provided for @chooseYourRole.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get chooseYourRole;

  /// No description provided for @selectYourRoleToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Select your role to get started'**
  String get selectYourRoleToGetStarted;

  /// No description provided for @teamLeaderRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Create and manage a team'**
  String get teamLeaderRoleDescription;

  /// No description provided for @teamMemberRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Join an existing team'**
  String get teamMemberRoleDescription;

  /// No description provided for @mapsStoredOffline.
  ///
  /// In en, this message translates to:
  /// **'Maps Stored Offline'**
  String get mapsStoredOffline;

  /// No description provided for @noCachedRegions.
  ///
  /// In en, this message translates to:
  /// **'No cached regions'**
  String get noCachedRegions;

  /// No description provided for @downloadRegionFromMapPage.
  ///
  /// In en, this message translates to:
  /// **'Download a region from the map page'**
  String get downloadRegionFromMapPage;

  /// No description provided for @cachedMapsExplanation.
  ///
  /// In en, this message translates to:
  /// **'These are your cached maps which are stored offline temporarily. They are downloaded when you zoom into a new location in Maps so that you can access this map while you are not connected to the internet. You can delete maps stored offline using Clear Cache in settings to free up storage.'**
  String get cachedMapsExplanation;

  /// No description provided for @latestRegion.
  ///
  /// In en, this message translates to:
  /// **'Latest Region'**
  String get latestRegion;

  /// No description provided for @tilesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} tiles'**
  String tilesProgress(String done, String total);

  /// No description provided for @regionCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get regionCenter;

  /// No description provided for @boundingBox.
  ///
  /// In en, this message translates to:
  /// **'Bounding Box'**
  String get boundingBox;

  /// No description provided for @zoomRange.
  ///
  /// In en, this message translates to:
  /// **'Zoom Range'**
  String get zoomRange;

  /// No description provided for @tiles.
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get tiles;

  /// No description provided for @cachedRegionPreview.
  ///
  /// In en, this message translates to:
  /// **'Cached Region Preview - Center: {coords}'**
  String cachedRegionPreview(String coords);

  /// No description provided for @couldNotGetYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get your current location. Check that location access is allowed.'**
  String get couldNotGetYourLocation;

  /// No description provided for @viewOfflineMaps.
  ///
  /// In en, this message translates to:
  /// **'View offline maps'**
  String get viewOfflineMaps;

  /// No description provided for @mapLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the map. Please try again.'**
  String get mapLoadFailed;

  /// No description provided for @loadingMapForYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading the map for your location...'**
  String get loadingMapForYourLocation;

  /// No description provided for @refreshOfflineRegion.
  ///
  /// In en, this message translates to:
  /// **'Refresh Offline Region'**
  String get refreshOfflineRegion;

  /// No description provided for @filterMarkers.
  ///
  /// In en, this message translates to:
  /// **'Filter markers'**
  String get filterMarkers;

  /// No description provided for @filterMapMarkers.
  ///
  /// In en, this message translates to:
  /// **'Filter Map Markers'**
  String get filterMapMarkers;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Kapok'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Coordinate disaster response efforts with your team. Manage tasks, track progress, and respond to emergencies efficiently.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Works Completely Offline'**
  String get onboardingOfflineTitle;

  /// No description provided for @onboardingOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'No internet? No problem. Create tasks, manage teams, and coordinate response efforts even without connectivity. Everything syncs automatically when you reconnect.'**
  String get onboardingOfflineBody;

  /// No description provided for @onboardingTeamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Coordination'**
  String get onboardingTeamsTitle;

  /// No description provided for @onboardingTeamsBody.
  ///
  /// In en, this message translates to:
  /// **'Create teams with unique join codes. Assign roles, manage members, and keep everyone synchronized on priorities and responsibilities.'**
  String get onboardingTeamsBody;

  /// No description provided for @onboardingTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Task Management'**
  String get onboardingTasksTitle;

  /// No description provided for @onboardingTasksBody.
  ///
  /// In en, this message translates to:
  /// **'Create location-based tasks with priorities and categories. Assign to team members, track status, and visualize everything on an interactive map.'**
  String get onboardingTasksBody;

  /// No description provided for @dataMayBeOutdated.
  ///
  /// In en, this message translates to:
  /// **'Data may be outdated — last synced over 30 min ago'**
  String get dataMayBeOutdated;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @filterByDateCreated.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date Created'**
  String get filterByDateCreated;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get customRange;

  /// No description provided for @timeInStatusShort.
  ///
  /// In en, this message translates to:
  /// **'{time} in status'**
  String timeInStatusShort(String time);

  /// No description provided for @onlyLeadersCanCreateTeams.
  ///
  /// In en, this message translates to:
  /// **'Only team leaders and admins can create teams'**
  String get onlyLeadersCanCreateTeams;

  /// No description provided for @teamCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Created Successfully!'**
  String get teamCreatedTitle;

  /// No description provided for @teamNameValue.
  ///
  /// In en, this message translates to:
  /// **'Team Name: {name}'**
  String teamNameValue(String name);

  /// No description provided for @shareCodeWithYourTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your team members'**
  String get shareCodeWithYourTeamMembers;

  /// No description provided for @teamUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Team updated successfully'**
  String get teamUpdatedSuccessfully;

  /// No description provided for @adminsHaveAccessToAllTeams.
  ///
  /// In en, this message translates to:
  /// **'Admins have access to all teams'**
  String get adminsHaveAccessToAllTeams;

  /// No description provided for @clearCacheConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will clear approximately {size} KB of locally saved data (tasks, teams, filters). Your language and theme are kept. You will need to sync again after clearing.'**
  String clearCacheConfirmBody(String size);

  /// No description provided for @clearCacheFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not clear saved data. Please try again.'**
  String get clearCacheFailed;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task? This action cannot be undone.'**
  String get deleteTaskConfirm;

  /// No description provided for @helpEditTaskTip.
  ///
  /// In en, this message translates to:
  /// **'Tap the pencil icon to edit the task name, description, priority, and more.'**
  String get helpEditTaskTip;

  /// No description provided for @helpShareTaskTip.
  ///
  /// In en, this message translates to:
  /// **'Use the share button to send task details to others.'**
  String get helpShareTaskTip;

  /// No description provided for @helpDeleteTaskTip.
  ///
  /// In en, this message translates to:
  /// **'Tap the trash icon to permanently delete this task.'**
  String get helpDeleteTaskTip;

  /// No description provided for @completing.
  ///
  /// In en, this message translates to:
  /// **'Completing'**
  String get completing;

  /// No description provided for @helpCompletingTaskTip.
  ///
  /// In en, this message translates to:
  /// **'Change the status to \"Completed\" using the status dropdown and save to mark the task done.'**
  String get helpCompletingTaskTip;

  /// No description provided for @shareTask.
  ///
  /// In en, this message translates to:
  /// **'Share task'**
  String get shareTask;

  /// No description provided for @pleaseEnterATitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get pleaseEnterATitle;

  /// No description provided for @timeInStatusNamed.
  ///
  /// In en, this message translates to:
  /// **'Time in {status}'**
  String timeInStatusNamed(String status);

  /// No description provided for @unknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get unknownDate;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDeniedPermanently.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied permanently'**
  String get locationPermissionDeniedPermanently;

  /// No description provided for @couldNotGetCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get current location'**
  String get couldNotGetCurrentLocation;

  /// No description provided for @usingDefaultLocation.
  ///
  /// In en, this message translates to:
  /// **'{reason}. Using default location.'**
  String usingDefaultLocation(String reason);

  /// No description provided for @locationSet.
  ///
  /// In en, this message translates to:
  /// **'Location set: {location}'**
  String locationSet(String location);

  /// No description provided for @enterAddressOrSelectOnMap.
  ///
  /// In en, this message translates to:
  /// **'Please enter an address or select a location on the map'**
  String get enterAddressOrSelectOnMap;

  /// No description provided for @addressNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find that address. Check it and try again.'**
  String get addressNotFound;

  /// No description provided for @helpTaskNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Name & Description'**
  String get helpTaskNameTitle;

  /// No description provided for @helpTaskNameTip.
  ///
  /// In en, this message translates to:
  /// **'Give the task a clear name (3–100 chars) and an optional description.'**
  String get helpTaskNameTip;

  /// No description provided for @helpPriorityTip.
  ///
  /// In en, this message translates to:
  /// **'Set Low, Medium, or High priority so team members know what to tackle first.'**
  String get helpPriorityTip;

  /// No description provided for @helpLocationTip.
  ///
  /// In en, this message translates to:
  /// **'Tap on the map or use the location button to pin the task to a specific spot.'**
  String get helpLocationTip;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignment;

  /// No description provided for @helpAssignmentTip.
  ///
  /// In en, this message translates to:
  /// **'Assign the task to a team member or leave it unassigned for anyone to pick up.'**
  String get helpAssignmentTip;

  /// No description provided for @taskCreatedNamed.
  ///
  /// In en, this message translates to:
  /// **'Task \"{title}\" created successfully'**
  String taskCreatedNamed(String title);

  /// No description provided for @fetchingCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching current location...'**
  String get fetchingCurrentLocation;

  /// No description provided for @tapMapToSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap on the map to select a location for your task'**
  String get tapMapToSelectLocation;

  /// No description provided for @pleaseEnterATaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task title'**
  String get pleaseEnterATaskTitle;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be 100 characters or less'**
  String get titleTooLong;

  /// No description provided for @enterTaskDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Enter task description (optional)'**
  String get enterTaskDescriptionOptional;

  /// No description provided for @descriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Description must be 500 characters or less'**
  String get descriptionTooLong;

  /// No description provided for @addressOrCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Address or coordinates'**
  String get addressOrCoordinates;

  /// No description provided for @searchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search address'**
  String get searchAddress;

  /// No description provided for @teamRequired.
  ///
  /// In en, this message translates to:
  /// **'Team *'**
  String get teamRequired;

  /// No description provided for @selectATeam.
  ///
  /// In en, this message translates to:
  /// **'Select a team'**
  String get selectATeam;

  /// No description provided for @pleaseSelectATeam.
  ///
  /// In en, this message translates to:
  /// **'Please select a team'**
  String get pleaseSelectATeam;

  /// No description provided for @selectTeamFirstToAssign.
  ///
  /// In en, this message translates to:
  /// **'Select a team first to assign task'**
  String get selectTeamFirstToAssign;

  /// No description provided for @selectATeamMember.
  ///
  /// In en, this message translates to:
  /// **'Select a team member'**
  String get selectATeamMember;

  /// No description provided for @selectLocationOnMapOrAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a location on the map or enter an address'**
  String get selectLocationOnMapOrAddress;

  /// No description provided for @teamDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Team deleted successfully'**
  String get teamDeletedSuccessfully;

  /// No description provided for @shareThisCodeWithTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Share this code with team members'**
  String get shareThisCodeWithTeamMembers;

  /// No description provided for @joinMyTeamMessage.
  ///
  /// In en, this message translates to:
  /// **'Join my team on Kapok! Team code: {code}'**
  String joinMyTeamMessage(String code);

  /// No description provided for @noMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get noMembersFound;

  /// No description provided for @loadMembersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load team members. Please try again.'**
  String get loadMembersFailed;

  /// No description provided for @leadsThisTeam.
  ///
  /// In en, this message translates to:
  /// **'Leads this team'**
  String get leadsThisTeam;

  /// No description provided for @assignedTasksCount.
  ///
  /// In en, this message translates to:
  /// **'Assigned Tasks ({count})'**
  String assignedTasksCount(String count);

  /// No description provided for @noAssignedTasks.
  ///
  /// In en, this message translates to:
  /// **'No assigned tasks'**
  String get noAssignedTasks;

  /// No description provided for @noTasksYetCreateOne.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet. Create one to get started!'**
  String get noTasksYetCreateOne;

  /// No description provided for @loadTasksFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks. Please try again.'**
  String get loadTasksFailed;

  /// No description provided for @memberWillBeRemovedFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from {team}.'**
  String memberWillBeRemovedFrom(String name, String team);

  /// No description provided for @memberRemovedFromTeam.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from team'**
  String memberRemovedFromTeam(String name);

  /// No description provided for @deleteTeamConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete this team? This action cannot be undone. All team members will be removed from the team.'**
  String get deleteTeamConfirm;

  /// No description provided for @deletingTeam.
  ///
  /// In en, this message translates to:
  /// **'Deleting team...'**
  String get deletingTeam;

  /// No description provided for @leaveTeamConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave {team}? Any tasks assigned to you in this team will be unassigned.'**
  String leaveTeamConfirm(String team);

  /// No description provided for @youHaveLeftTeam.
  ///
  /// In en, this message translates to:
  /// **'You have left {team}'**
  String youHaveLeftTeam(String team);

  /// No description provided for @startupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Kapok couldn\'t start'**
  String get startupFailedTitle;

  /// No description provided for @startupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again. If this keeps happening, contact support.'**
  String get startupFailedBody;

  /// No description provided for @failedChangesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change couldn\'t be uploaded} other{{count} changes couldn\'t be uploaded}}'**
  String failedChangesCount(int count);

  /// No description provided for @failedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'The server refused these changes. You may no longer have access, or the team may be closed. Try again, or discard them to use the server\'s version.'**
  String get failedChangesBody;

  /// No description provided for @failedChangeOther.
  ///
  /// In en, this message translates to:
  /// **'Other change'**
  String get failedChangeOther;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @offlineMapsNotOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Offline maps aren\'t available in the web version. Use the Kapok app on iOS or Android to save maps to your device.'**
  String get offlineMapsNotOnWeb;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You need an internet connection to do this.'**
  String get errorOffline;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorPermissionDenied;

  /// No description provided for @errorEmailNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is not registered. Please sign up first.'**
  String get errorEmailNotRegistered;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get errorWrongPassword;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check your credentials and try again.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address format.'**
  String get errorInvalidEmail;

  /// No description provided for @errorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errorUserDisabled;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get errorTooManyRequests;

  /// No description provided for @errorSignInNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Sign in is not allowed. Please contact support.'**
  String get errorSignInNotAllowed;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please sign in instead.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use a stronger password.'**
  String get errorWeakPassword;

  /// No description provided for @errorSignUpsDisabled.
  ///
  /// In en, this message translates to:
  /// **'New sign-ups are currently disabled. Please contact support.'**
  String get errorSignUpsDisabled;

  /// No description provided for @errorRecentLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign out and sign back in, then try again.'**
  String get errorRecentLoginRequired;

  /// No description provided for @errorNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in.'**
  String get errorNotSignedIn;

  /// No description provided for @errorSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign in. Please try again.'**
  String get errorSignInFailed;

  /// No description provided for @errorSignUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create account. Please try again.'**
  String get errorSignUpFailed;

  /// No description provided for @errorSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign out. Please try again.'**
  String get errorSignOutFailed;

  /// No description provided for @errorPasswordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send password reset email.'**
  String get errorPasswordResetFailed;

  /// No description provided for @errorProfileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile. Please try again.'**
  String get errorProfileUpdateFailed;

  /// No description provided for @errorRoleChangeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This account cannot change its role here.'**
  String get errorRoleChangeNotAllowed;

  /// No description provided for @errorRoleChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change role. Please try again.'**
  String get errorRoleChangeFailed;

  /// No description provided for @errorLeadsTeamCannotStepDown.
  ///
  /// In en, this message translates to:
  /// **'You lead an active team. Transfer leadership to another member from the team page before switching to team member.'**
  String get errorLeadsTeamCannotStepDown;

  /// No description provided for @errorLeadsTeamCannotDelete.
  ///
  /// In en, this message translates to:
  /// **'You lead one or more active teams. Transfer leadership to another team leader, or close the team, before deleting your account.'**
  String get errorLeadsTeamCannotDelete;

  /// No description provided for @errorAccountHasNoEmail.
  ///
  /// In en, this message translates to:
  /// **'This account has no email address, so it cannot be verified for deletion.'**
  String get errorAccountHasNoEmail;

  /// No description provided for @errorDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account. Please try again.'**
  String get errorDeleteAccountFailed;

  /// No description provided for @errorTeamNotFound.
  ///
  /// In en, this message translates to:
  /// **'Team not found.'**
  String get errorTeamNotFound;

  /// No description provided for @errorInvalidTeamCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid team code. Please check the code and try again.'**
  String get errorInvalidTeamCode;

  /// No description provided for @errorAlreadyTeamMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this team.'**
  String get errorAlreadyTeamMember;

  /// No description provided for @errorTeamNotJoinable.
  ///
  /// In en, this message translates to:
  /// **'Could not join this team. It may be closed or full.'**
  String get errorTeamNotJoinable;

  /// No description provided for @errorJoinTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to join team. Please try again.'**
  String get errorJoinTeamFailed;

  /// No description provided for @errorCreateTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create team. Please try again.'**
  String get errorCreateTeamFailed;

  /// No description provided for @errorLoadTeamsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load teams. Please try again.'**
  String get errorLoadTeamsFailed;

  /// No description provided for @errorUpdateTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update team. Please try again.'**
  String get errorUpdateTeamFailed;

  /// No description provided for @errorLeaveTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to leave team. Please try again.'**
  String get errorLeaveTeamFailed;

  /// No description provided for @errorLeaderCannotLeave.
  ///
  /// In en, this message translates to:
  /// **'The team leader cannot leave the team. Transfer leadership first.'**
  String get errorLeaderCannotLeave;

  /// No description provided for @errorNotTeamMember.
  ///
  /// In en, this message translates to:
  /// **'This user is not a member of the team.'**
  String get errorNotTeamMember;

  /// No description provided for @errorLeaderOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the team leader can do this.'**
  String get errorLeaderOnly;

  /// No description provided for @errorLeaderOrAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the team leader or an admin can do this.'**
  String get errorLeaderOrAdminOnly;

  /// No description provided for @errorCloseTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to close team. Please try again.'**
  String get errorCloseTeamFailed;

  /// No description provided for @errorDeleteTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete team. Please try again.'**
  String get errorDeleteTeamFailed;

  /// No description provided for @errorLoadMembersFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load team members. Please try again.'**
  String get errorLoadMembersFailed;

  /// No description provided for @errorCannotRemoveLeader.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove the team leader. Transfer leadership first.'**
  String get errorCannotRemoveLeader;

  /// No description provided for @errorRemoveMemberFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove member. Please try again.'**
  String get errorRemoveMemberFailed;

  /// No description provided for @errorChangeProfessionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change profession. Please try again.'**
  String get errorChangeProfessionFailed;

  /// No description provided for @errorNewLeaderNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Only members with a Team Leader account can become team leader.'**
  String get errorNewLeaderNotEligible;

  /// No description provided for @errorTransferFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to transfer leadership. Please try again.'**
  String get errorTransferFailed;

  /// No description provided for @errorTaskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Task title is required.'**
  String get errorTaskTitleRequired;

  /// No description provided for @errorTaskTeamRequired.
  ///
  /// In en, this message translates to:
  /// **'Task must be assigned to a team.'**
  String get errorTaskTeamRequired;

  /// No description provided for @errorTaskCreateDenied.
  ///
  /// In en, this message translates to:
  /// **'You cannot create tasks in this team. It may be closed, or you may no longer be a member.'**
  String get errorTaskCreateDenied;

  /// No description provided for @errorCreateTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create task. Please try again.'**
  String get errorCreateTaskFailed;

  /// No description provided for @errorTaskNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found.'**
  String get errorTaskNotFound;

  /// No description provided for @errorLoadTasksFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tasks. Please try again.'**
  String get errorLoadTasksFailed;

  /// No description provided for @errorUpdateTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update task. Please try again.'**
  String get errorUpdateTaskFailed;

  /// No description provided for @errorTaskEditDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to edit this task.'**
  String get errorTaskEditDenied;

  /// No description provided for @errorStatusChangeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only team leaders and admins can skip steps or reverse a task status.'**
  String get errorStatusChangeNotAllowed;

  /// No description provided for @errorDeleteTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete task. Please try again.'**
  String get errorDeleteTaskFailed;

  /// No description provided for @locationTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off in Settings'**
  String get locationTurnedOff;

  /// No description provided for @allowLocationInPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Allow location access for Kapok in your phone\'s settings first'**
  String get allowLocationInPhoneSettings;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
