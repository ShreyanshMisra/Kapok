// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appVersion => '1.0.0';

  @override
  String get login => 'Login';

  @override
  String get createAccount => 'Create Account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get name => 'Name';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get signOut => 'Sign Out';

  @override
  String get admin => 'Admin';

  @override
  String get teamLeader => 'Team Leader';

  @override
  String get teamMember => 'Team Member';

  @override
  String get medical => 'Medical';

  @override
  String get engineering => 'Engineering';

  @override
  String get carpentry => 'Carpentry';

  @override
  String get plumbing => 'Plumbing';

  @override
  String get construction => 'Construction';

  @override
  String get electrical => 'Electrical';

  @override
  String get supplies => 'Supplies';

  @override
  String get transportation => 'Transportation';

  @override
  String get other => 'Other';

  @override
  String get home => 'Home';

  @override
  String get map => 'Map';

  @override
  String get tasks => 'Tasks';

  @override
  String get teams => 'Teams';

  @override
  String get profile => 'Profile';

  @override
  String get about => 'About';

  @override
  String get settings => 'Settings';

  @override
  String get createTask => 'Create Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String get taskName => 'Task Name';

  @override
  String get taskDescription => 'Task Description';

  @override
  String get taskSeverity => 'Task Severity';

  @override
  String get taskCompleted => 'Task Completed';

  @override
  String get assignedTo => 'Assigned To';

  @override
  String get teamName => 'Team Name';

  @override
  String get location => 'Location';

  @override
  String get myTasks => 'My Tasks';

  @override
  String get teamTasks => 'Team Tasks';

  @override
  String get allTasks => 'All Tasks';

  @override
  String get noTasksYet => 'No Tasks Yet';

  @override
  String get createYourFirstTaskToGetStarted =>
      'Create your first task to get started with disaster response coordination';

  @override
  String get errorLoadingTasks => 'Error Loading Tasks';

  @override
  String get retry => 'Retry';

  @override
  String get completed => 'Completed';

  @override
  String get high => 'High';

  @override
  String get medium => 'Medium';

  @override
  String get low => 'Low';

  @override
  String get assignedToLabel => 'Assigned to';

  @override
  String get assignedToNone => 'Assigned to none';

  @override
  String get pending => 'Pending';

  @override
  String get dueDate => 'Due Date';

  @override
  String get searchTasks => 'Search tasks...';

  @override
  String get allStatuses => 'All Statuses';

  @override
  String get allPriorities => 'All Priorities';

  @override
  String get unassignedTasks => 'Unassigned';

  @override
  String get deletedUser => 'Deleted user';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get filterByStatus => 'Filter by Status';

  @override
  String get filterByPriority => 'Filter by Priority';

  @override
  String get filterByAssignment => 'Filter by Assignment';

  @override
  String get noTasksMatchFilters => 'No Tasks Match Filters';

  @override
  String get tryAdjustingFilters =>
      'Try adjusting your filters to see more results';

  @override
  String get taskCategory => 'Task Category';

  @override
  String get allCategories => 'All Categories';

  @override
  String get filterByCategory => 'Filter by Category';

  @override
  String get category => 'Category';

  @override
  String get pastDay => 'Past Day';

  @override
  String get pastWeek => 'Past Week';

  @override
  String get validationEmailRequired => 'Email is required';

  @override
  String get validationEmailInvalid => 'Please enter a valid email address';

  @override
  String get validationPasswordRequired => 'Password is required';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 6 characters';

  @override
  String get validationPasswordsNoMatch => 'Passwords do not match';

  @override
  String get validationNameRequired => 'Name is required';

  @override
  String get validationNameTooShort => 'Name must be at least 2 characters';

  @override
  String get validationNameTooLong => 'Name must be less than 50 characters';

  @override
  String get validationTeamCodeRequired => 'Team code is required';

  @override
  String get validationTeamCodeTooShort =>
      'Team code must be at least 4 characters';

  @override
  String get validationTeamCodeTooLong =>
      'Team code must be less than 20 characters';

  @override
  String get validationTeamCodeAlphanumeric =>
      'Team code can only contain letters and numbers';

  @override
  String get validationTeamNameRequired => 'Team name is required';

  @override
  String get validationTeamNameTooShort =>
      'Team name must be at least 3 characters';

  @override
  String get validationTeamNameTooLong =>
      'Team name must be less than 50 characters';

  @override
  String get validationTaskNameRequired => 'Task name is required';

  @override
  String get validationTaskNameTooShort =>
      'Task name must be at least 3 characters';

  @override
  String get validationTaskNameTooLong =>
      'Task name must be less than 100 characters';

  @override
  String get validationTaskDescTooLong =>
      'Description must be less than 500 characters';

  @override
  String get validationFieldRequired => 'This field is required';

  @override
  String get oneStar => '1 Star';

  @override
  String get twoStars => '2 Stars';

  @override
  String get threeStars => '3 Stars';

  @override
  String get inProgress => 'In Progress';

  @override
  String get severity1 => 'Low (1)';

  @override
  String get severity2 => 'Low-Medium (2)';

  @override
  String get severity3 => 'Medium (3)';

  @override
  String get severity4 => 'High (4)';

  @override
  String get severity5 => 'Critical (5)';

  @override
  String get createTeam => 'Create Team';

  @override
  String get joinTeam => 'Join Team';

  @override
  String get teamCode => 'Team Code';

  @override
  String get teamMembers => 'Team Members';

  @override
  String get removeMember => 'Remove Member';

  @override
  String get closeTeam => 'Close Team';

  @override
  String get currentLocation => 'Current Location';

  @override
  String get searchLocation => 'Search Location';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get role => 'Role';

  @override
  String get profession => 'Profession';

  @override
  String get changeProfession => 'Change profession';

  @override
  String changeProfessionFor(String name) {
    return 'Change profession for $name';
  }

  @override
  String professionChangedTo(String name, String profession) {
    return '$name\'s profession changed to $profession';
  }

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Español';

  @override
  String get locationServices => 'Location Services';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get data => 'Data';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String cachedLocallyKB(int kb) {
    return '~$kb KB cached locally';
  }

  @override
  String get unsyncedChangesTitle => 'Unsynced changes';

  @override
  String unsyncedChangesMessage(int count) {
    return 'You have $count change(s) that haven\'t been uploaded yet. Signing out will permanently discard them. To keep them, connect to the internet and wait for syncing to finish before signing out.';
  }

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get appVersionLabel => 'App Version';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get close => 'Close';

  @override
  String get continueText => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get selectTheme => 'Select Theme';

  @override
  String get system => 'Default';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get allowAppToAccessYourLocationForTaskMapping =>
      'Allow app to access your location for task mapping';

  @override
  String get cacheClearedSuccessfully => 'Cache cleared successfully';

  @override
  String get offlineBanner =>
      'You\'re offline — changes will sync when connected';

  @override
  String get syncError => 'Sync error';

  @override
  String get lastSynced => 'Last synced';

  @override
  String get statusHistory => 'Status History';

  @override
  String get loading => 'Loading...';

  @override
  String get syncing => 'Syncing...';

  @override
  String get offline => 'Offline';

  @override
  String get online => 'Online';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get confirmSignOut => 'Are you sure you want to sign out?';

  @override
  String get confirmCloseTeam => 'Are you sure you want to close this team?';

  @override
  String get confirmRemoveMember =>
      'Are you sure you want to remove this member?';

  @override
  String get viewTermsOfService => 'View Terms of Service';

  @override
  String get iAgree => 'I Agree';

  @override
  String get pleaseReadAndAgreeToTheFollowingTerms =>
      'Please read and agree to the following terms:';

  @override
  String get iHaveReadAndAgreeToTheTermsOfService =>
      'I have read and agree to the Terms of Service';

  @override
  String get pleaseAgreeToTheTermsOfServiceToContinue =>
      'Please agree to the Terms of Service to continue.';

  @override
  String get termsOfServiceAccepted => 'Terms of Service accepted';

  @override
  String get taskUpdated => 'Task updated successfully';

  @override
  String get taskDeleted => 'Task deleted successfully';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get teamNotFound => 'Team not found';

  @override
  String get signIn => 'Sign In';

  @override
  String get dontHaveAnAccount => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign Up';

  @override
  String get userNotAuthenticated => 'User not authenticated';

  @override
  String get accountInformation => 'Account Information';

  @override
  String get teamId => 'Team ID';

  @override
  String get userId => 'User ID';

  @override
  String get ourMission => 'Our Mission';

  @override
  String get ourMissionDescription =>
      'Kapok is designed to help coordinate volunteers for disaster response efforts. The app enables teams to work together efficiently during crisis situations by providing real-time task management, team coordination, and location-based services.';

  @override
  String get keyFeatures => 'Key Features';

  @override
  String get keyFeaturesDescription =>
      '• Real-time task management and assignment\n• Team creation and member coordination\n• Location-based task mapping\n• Offline-first functionality for remote areas\n• Bilingual support (English and Spanish)\n• Role-based access control\n• Secure authentication and encrypted data transfer';

  @override
  String get technology => 'Technology';

  @override
  String get technologyDescription =>
      'Kapok is built using mobile technologies including Flutter for cross-platform development, Firebase for backend services, and Mapbox for location services. The app is designed to work even in areas with limited Internet connectivity.';

  @override
  String get builtWithLove =>
      'Built with ❤️ for disaster response coordination.';

  @override
  String get legal => 'Legal';

  @override
  String get legalDescription =>
      '© 2026 A Fair Resolution, LLC. All rights reserved. Kapok is owned by A Fair Resolution, LLC. Kapok is designed to assist in disaster response coordination. Users are responsible for their data and usage of the app and should comply with all applicable laws.';

  @override
  String get acknowledgements => 'Acknowledgements';

  @override
  String get acknowledgementsSubtitle => 'The people who made Kapok possible';

  @override
  String get acknowledgementsIntro =>
      'Thank you to all who inspired and assisted in the creation of Kapok: multidisciplinary and multilingual volunteers from many nations: software developers, RNs, online dispute resolution experts, attorneys, and hurricane survivor family members. Inspired by the dedication and resilience of first responders and survivors, we seek to harness technology to assist in disaster prevention and response.';

  @override
  String get acknowledgementsProjectLeaders => 'Project Leaders';

  @override
  String get acknowledgementsProjectLeadersNames =>
      'Leah Wing\nNatasha Sustache';

  @override
  String get acknowledgementsInspiration => 'Inspiration';

  @override
  String get acknowledgementsInspirationNames =>
      'Natasha S.\nJustin J.\nRuth S.\nRoxanna G.\nKerry G.\nEleanor G.\nMelina A.\nOther disaster medical responders';

  @override
  String get acknowledgementsThankYou => 'Thank you';

  @override
  String get acknowledgementsThankYouNames =>
      'Brian R.\nSiddartha S.\nNishant A.\nAparimit C.\nShreyansh M.\nBrian N.\nFuming Z.\nLimbani C.\nAdhiraj C.\nAdvait G.';

  @override
  String get acknowledgementsThanksAlsoTo => 'Thanks also to';

  @override
  String get acknowledgementsThanksAlsoToNames =>
      'Shriya S.\nNitya V.\nJonathan Z.\nKiran B. K.\nNgoc D. N.\nDia S.\nKhushi R.\nAastha A.\nArushi A.\nKhushii S.\nEric W.\nPaul D.\nKevin L.\nYona V.-A.\nSuryam G.\nShobhit M.\nEmmet H.\nBhargavi P.\nAtharva S.\nAhmed K.\nThuy N.\nAtonbara D.-K.\nNigel P.\nBryan C.\nGaurav S.\nTejovrash A.\nMethasith R.\nYasmeen M.\nBrijesh V.\nMena I.\nLuke T.\nAndrew T.\nAlbi M.\nNihar K.\nRishi P.\nPrasad A.\nSelena L.\nPhoebe L.\nRishab M.\nKhang N.\nAnh T.\nSnigdha T.\nYusef W.\nIan D’S.\nSapna P.\nShreya M.\nSarah W.\nEzinne O.\nDarrell M.\nEmma W.\nSha B.\nKhanh T. T. D.-M.\nChristopher G.\nJose A. O.\nJanet M.\nVikki R.\nCrystal P.\nVal N.\nChris D.\nSasha R.\nAshley W.\nJessica R.\nNoe H.\nA Fair Resolution, LLC';

  @override
  String get doNotEnterPersonalNamesNote =>
      'Do not enter any person\'s name in the task.';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get legalDraftNotice =>
      'This document is a draft pending final legal review. Placeholders in square brackets will be filled in before public release.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountWarningTitle => 'Delete your account?';

  @override
  String get deleteAccountWarningBody =>
      'This permanently removes your profile and signs you out. Tasks you created or were assigned to will be kept for your team but anonymized (your name is replaced with \"deleted_user\"). This cannot be undone.';

  @override
  String get deleteAccountConfirmPrompt => 'Type DELETE to confirm';

  @override
  String get deleteAccountConfirmWord => 'DELETE';

  @override
  String get deleteAccountPasswordPrompt =>
      'Enter your password to confirm it\'s you';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';

  @override
  String get accountRoleSwitchSubtitle =>
      'Team leaders can create and manage teams';

  @override
  String get changeRoleTitle => 'Change your role?';

  @override
  String get changeRoleToLeaderBody =>
      'As a team leader you can create teams and manage their members and tasks. You can switch back at any time.';

  @override
  String get changeRoleToMemberBody =>
      'As a team member you will no longer be able to create or manage teams. If you lead an active team, transfer leadership first.';

  @override
  String get changeRoleConfirm => 'Change role';

  @override
  String roleChangedTo(String role) {
    return 'Your role is now $role.';
  }

  @override
  String get kapokIcon => 'Kapok Icon';

  @override
  String get kapokIconDescription =>
      'Inspiration: The Living Tree\n\nAt the heart of the design is a majestic kapok tree, its sprawling canopy symbolizing the robust network of individuals united in a mission of disaster response. Every leaf and branch represents the vital links between team members, emphasizing collaboration, rapid response, and the collective strength that drives Kapok\'s initiative forward.';

  @override
  String get diggingDeeperTechRoots => 'Digging Deeper: Tech Roots';

  @override
  String get diggingDeeperTechRootsDescription =>
      'Beneath the tree, an intricate network of roots unfolds like a circuit board, illustrating that the foundation of Kapok\'s operation is deeply embedded in advanced technology. This creative fusion of natural form and technical precision speaks to the modern, adaptive strategies the team employs in the face of adversity. The Kapok app was made for you.';

  @override
  String get myTeams => 'My Teams';

  @override
  String get errorLoadingTeams => 'Error loading teams';

  @override
  String get createNewTask => 'Create New Task';

  @override
  String get enterTaskTitle => 'Enter task title';

  @override
  String get markAsCompleted => 'Mark as Completed';

  @override
  String get save => 'Save';

  @override
  String get noTeamsYet => 'No Teams Yet';

  @override
  String get member => 'member';

  @override
  String get members => 'members';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get joinAnExistingTeamOrCreateANewOneToGetStarted =>
      'Join an existing team or create a new one to get started with disaster response coordination.';

  @override
  String get taskTitle => 'Task Title';

  @override
  String get description => 'Description';

  @override
  String get priority => 'Priority';

  @override
  String get assignedToOptional => 'Assigned To (Optional)';

  @override
  String get fullName => 'Full Name';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetYourPassword => 'Reset Your Password';

  @override
  String get resetPasswordDescription =>
      'Enter your email address and we\'ll send you a link to reset your password.';

  @override
  String get resetPasswordEmailSentDescription =>
      'We\'ve sent a password reset link to your email address. Please check your inbox and follow the instructions to reset your password.';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get sendResetEmail => 'Send Reset Email';

  @override
  String get emailSentSuccessfully => 'Email Sent Successfully!';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get resetPasswordHelpText =>
      'If you don\'t receive an email within a few minutes, check your spam folder or try again.';

  @override
  String passwordResetEmailSentTo(String email) {
    return 'Password reset email sent to $email';
  }

  @override
  String get byCreatingAnAccountYouAgreeToOurTermsOfServiceAndPrivacyPolicy =>
      'By creating an account, you agree to our Terms of Service and Privacy Policy.';

  @override
  String get createNewTeam => 'Create New Team';

  @override
  String get enterTeamName => 'Enter team name';

  @override
  String get descriptionOptional => 'Description (Optional)';

  @override
  String get briefDescriptionOfTheTeamsPurpose =>
      'Brief description of the team\'s purpose';

  @override
  String get teamLeaderBenefits => 'Team Leader Functionalities';

  @override
  String get teamLeaderBenefitsDescription =>
      '• Generate team codes for members to join\n• View and manage all team tasks\n• Assign tasks to team members\n• Edit task priorities and completion status\n• Manage team members';

  @override
  String get youMustBeLoggedInToCreateTeams =>
      'You must be logged in to create teams';

  @override
  String get joinATeam => 'Join a Team';

  @override
  String get enterTheTeamCodeProvidedByYourTeamLeader =>
      'Enter the team code provided by your team leader';

  @override
  String get enter6CharacterTeamCode => 'Enter 6-character team code';

  @override
  String get pleaseEnterATeamCode => 'Please enter a team code';

  @override
  String get teamCodeMustBe6Characters => 'Team code must be 6 characters';

  @override
  String get howToGetATeamCode => 'How to get a team code';

  @override
  String get howToGetATeamCodeDescription =>
      'Ask your team leader to provide you with a 6-character team code. This code allows you to join their team and participate in disaster response coordination.';

  @override
  String get youMustBeLoggedInToJoinTeams =>
      'You must be logged in to join teams';

  @override
  String successfullyJoinedTeam(String teamName) {
    return 'Successfully joined team \"$teamName\"!';
  }

  @override
  String get taskDetails => 'Task Details';

  @override
  String get openTask => 'Open Task';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully!';

  @override
  String get editTeam => 'Edit Team';

  @override
  String get leaveTeam => 'Leave Team';

  @override
  String get teamCodeCopiedToClipboard => 'Team code copied to clipboard';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get share => 'Share';

  @override
  String get remove => 'Remove';

  @override
  String get makeTeamLeader => 'Make Team Leader';

  @override
  String get transferLeadership => 'Transfer Leadership';

  @override
  String get confirmTransferLeadership =>
      'Transfer leadership to this member? You will remain a member but will no longer be the leader.';

  @override
  String get transferLeadershipSuccess => 'Leadership transferred successfully';

  @override
  String get transferLeadershipDiscoverHintEligible =>
      'Transfer leadership: open the ⋮ menu above, or expand a member below who has a Team Leader account.';

  @override
  String get transferLeadershipNoEligibleExplanation =>
      'Transfer leadership only works for members who signed up with the Team Leader account type. Team Member accounts cannot become team leader yet. Invite someone who uses Team Leader, or ask a member to create a Team Leader account and rejoin.';

  @override
  String get transferLeadershipMemberNotEligibleSubtitle =>
      'Cannot receive leadership — Team Leader account required';

  @override
  String get action => 'Action';

  @override
  String get viewTeam => 'View Team';

  @override
  String get deleteTeam => 'Delete Team';

  @override
  String get viewAllTeams => 'View All Teams';

  @override
  String get permissions => 'Permissions';

  @override
  String get editOwnTasks => 'Edit Own Tasks';

  @override
  String get editAllTasks => 'Edit All Tasks';

  @override
  String get yourRole => 'Your Role';

  @override
  String get statusLabel => 'Status';

  @override
  String get titleLabel => 'Title';

  @override
  String get all => 'All';

  @override
  String get apply => 'Apply';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get ok => 'OK';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get Started';

  @override
  String get help => 'Help';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get created => 'Created';

  @override
  String coordinatesValue(String coords) {
    return 'Coordinates: $coords';
  }

  @override
  String get highPriority => 'High Priority';

  @override
  String get mediumPriority => 'Medium Priority';

  @override
  String get lowPriority => 'Low Priority';

  @override
  String get synced => 'Synced';

  @override
  String pendingCount(String count) {
    return '$count pending';
  }

  @override
  String get pageNotFound => 'Page Not Found';

  @override
  String get pageNotFoundDescription =>
      'The page you are looking for does not exist.';

  @override
  String get goHome => 'Go Home';

  @override
  String get chooseYourRole => 'Choose Your Role';

  @override
  String get selectYourRoleToGetStarted => 'Select your role to get started';

  @override
  String get teamLeaderRoleDescription => 'Create and manage a team';

  @override
  String get teamMemberRoleDescription => 'Join an existing team';

  @override
  String get mapsStoredOffline => 'Maps Stored Offline';

  @override
  String get noCachedRegions => 'No cached regions';

  @override
  String get downloadRegionFromMapPage => 'Download a region from the map page';

  @override
  String get cachedMapsExplanation =>
      'These are your cached maps which are stored offline temporarily. They are downloaded when you zoom into a new location in Maps so that you can access this map while you are not connected to the internet. You can delete maps stored offline using Clear Cache in settings to free up storage.';

  @override
  String get latestRegion => 'Latest Region';

  @override
  String tilesProgress(String done, String total) {
    return '$done/$total tiles';
  }

  @override
  String get regionCenter => 'Center';

  @override
  String get boundingBox => 'Bounding Box';

  @override
  String get zoomRange => 'Zoom Range';

  @override
  String get tiles => 'Tiles';

  @override
  String cachedRegionPreview(String coords) {
    return 'Cached Region Preview - Center: $coords';
  }

  @override
  String get couldNotGetYourLocation =>
      'Could not get your current location. Check that location access is allowed.';

  @override
  String get viewOfflineMaps => 'View offline maps';

  @override
  String get mapLoadFailed => 'Could not load the map. Please try again.';

  @override
  String get loadingMapForYourLocation =>
      'Loading the map for your location...';

  @override
  String get refreshOfflineRegion => 'Refresh Offline Region';

  @override
  String get filterMarkers => 'Filter markers';

  @override
  String get filterMapMarkers => 'Filter Map Markers';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Kapok';

  @override
  String get onboardingWelcomeBody =>
      'Coordinate disaster response efforts with your team. Manage tasks, track progress, and respond to emergencies efficiently.';

  @override
  String get onboardingOfflineTitle => 'Works Completely Offline';

  @override
  String get onboardingOfflineBody =>
      'No internet? No problem. Create tasks, manage teams, and coordinate response efforts even without connectivity. Everything syncs automatically when you reconnect.';

  @override
  String get onboardingTeamsTitle => 'Team Coordination';

  @override
  String get onboardingTeamsBody =>
      'Create teams with unique join codes. Assign roles, manage members, and keep everyone synchronized on priorities and responsibilities.';

  @override
  String get onboardingTasksTitle => 'Smart Task Management';

  @override
  String get onboardingTasksBody =>
      'Create location-based tasks with priorities and categories. Assign to team members, track status, and visualize everything on an interactive map.';

  @override
  String get dataMayBeOutdated =>
      'Data may be outdated — last synced over 30 min ago';

  @override
  String get anyDate => 'Any date';

  @override
  String get filterByDateCreated => 'Filter by Date Created';

  @override
  String get customRange => 'Custom range';

  @override
  String timeInStatusShort(String time) {
    return '$time in status';
  }

  @override
  String get onlyLeadersCanCreateTeams =>
      'Only team leaders and admins can create teams';

  @override
  String get teamCreatedTitle => 'Team Created Successfully!';

  @override
  String teamNameValue(String name) {
    return 'Team Name: $name';
  }

  @override
  String get shareCodeWithYourTeamMembers =>
      'Share this code with your team members';

  @override
  String get teamUpdatedSuccessfully => 'Team updated successfully';

  @override
  String get adminsHaveAccessToAllTeams => 'Admins have access to all teams';

  @override
  String clearCacheConfirmBody(String size) {
    return 'This will clear approximately $size KB of locally saved data (tasks, teams, filters). Your language and theme are kept. You will need to sync again after clearing.';
  }

  @override
  String get clearCacheFailed =>
      'Could not clear saved data. Please try again.';

  @override
  String get deleteTaskConfirm =>
      'Are you sure you want to delete this task? This action cannot be undone.';

  @override
  String get helpEditTaskTip =>
      'Tap the pencil icon to edit the task name, description, priority, and more.';

  @override
  String get helpShareTaskTip =>
      'Use the share button to send task details to others.';

  @override
  String get helpDeleteTaskTip =>
      'Tap the trash icon to permanently delete this task.';

  @override
  String get completing => 'Completing';

  @override
  String get helpCompletingTaskTip =>
      'Change the status to \"Completed\" using the status dropdown and save to mark the task done.';

  @override
  String get shareTask => 'Share task';

  @override
  String get pleaseEnterATitle => 'Please enter a title';

  @override
  String timeInStatusNamed(String status) {
    return 'Time in $status';
  }

  @override
  String get unknownDate => 'Unknown date';

  @override
  String get locationServicesDisabled => 'Location services are disabled';

  @override
  String get locationPermissionDeniedPermanently =>
      'Location permission denied permanently';

  @override
  String get couldNotGetCurrentLocation => 'Could not get current location';

  @override
  String usingDefaultLocation(String reason) {
    return '$reason. Using default location.';
  }

  @override
  String locationSet(String location) {
    return 'Location set: $location';
  }

  @override
  String get enterAddressOrSelectOnMap =>
      'Please enter an address or select a location on the map';

  @override
  String get addressNotFound =>
      'Could not find that address. Check it and try again.';

  @override
  String get helpTaskNameTitle => 'Task Name & Description';

  @override
  String get helpTaskNameTip =>
      'Give the task a clear name (3–100 chars) and an optional description.';

  @override
  String get helpPriorityTip =>
      'Set Low, Medium, or High priority so team members know what to tackle first.';

  @override
  String get helpLocationTip =>
      'Tap on the map or use the location button to pin the task to a specific spot.';

  @override
  String get assignment => 'Assignment';

  @override
  String get helpAssignmentTip =>
      'Assign the task to a team member or leave it unassigned for anyone to pick up.';

  @override
  String taskCreatedNamed(String title) {
    return 'Task \"$title\" created successfully';
  }

  @override
  String get fetchingCurrentLocation => 'Fetching current location...';

  @override
  String get tapMapToSelectLocation =>
      'Tap on the map to select a location for your task';

  @override
  String get pleaseEnterATaskTitle => 'Please enter a task title';

  @override
  String get titleTooLong => 'Title must be 100 characters or less';

  @override
  String get enterTaskDescriptionOptional =>
      'Enter task description (optional)';

  @override
  String get descriptionTooLong => 'Description must be 500 characters or less';

  @override
  String get addressOrCoordinates => 'Address or coordinates';

  @override
  String get searchAddress => 'Search address';

  @override
  String get teamRequired => 'Team *';

  @override
  String get selectATeam => 'Select a team';

  @override
  String get pleaseSelectATeam => 'Please select a team';

  @override
  String get selectTeamFirstToAssign => 'Select a team first to assign task';

  @override
  String get selectATeamMember => 'Select a team member';

  @override
  String get selectLocationOnMapOrAddress =>
      'Please select a location on the map or enter an address';

  @override
  String get teamDeletedSuccessfully => 'Team deleted successfully';

  @override
  String get shareThisCodeWithTeamMembers =>
      'Share this code with team members';

  @override
  String joinMyTeamMessage(String code) {
    return 'Join my team on Kapok! Team code: $code';
  }

  @override
  String get noMembersFound => 'No members found';

  @override
  String get loadMembersFailed =>
      'Could not load team members. Please try again.';

  @override
  String get leadsThisTeam => 'Leads this team';

  @override
  String assignedTasksCount(String count) {
    return 'Assigned Tasks ($count)';
  }

  @override
  String get noAssignedTasks => 'No assigned tasks';

  @override
  String get noTasksYetCreateOne => 'No tasks yet. Create one to get started!';

  @override
  String get loadTasksFailed => 'Could not load tasks. Please try again.';

  @override
  String memberWillBeRemovedFrom(String name, String team) {
    return '$name will be removed from $team.';
  }

  @override
  String memberRemovedFromTeam(String name) {
    return '$name removed from team';
  }

  @override
  String get deleteTeamConfirm =>
      'Are you sure you want to permanently delete this team? This action cannot be undone. All team members will be removed from the team.';

  @override
  String get deletingTeam => 'Deleting team...';

  @override
  String leaveTeamConfirm(String team) {
    return 'Are you sure you want to leave $team? Any tasks assigned to you in this team will be unassigned.';
  }

  @override
  String youHaveLeftTeam(String team) {
    return 'You have left $team';
  }

  @override
  String get startupFailedTitle => 'Kapok couldn\'t start';

  @override
  String get startupFailedBody =>
      'Check your internet connection and try again. If this keeps happening, contact support.';

  @override
  String failedChangesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes couldn\'t be uploaded',
      one: '1 change couldn\'t be uploaded',
    );
    return '$_temp0';
  }

  @override
  String get failedChangesBody =>
      'The server refused these changes. You may no longer have access, or the team may be closed. Try again, or discard them to use the server\'s version.';

  @override
  String get failedChangeOther => 'Other change';

  @override
  String get discard => 'Discard';

  @override
  String get offlineMapsNotOnWeb =>
      'Offline maps aren\'t available in the web version. Use the Kapok app on iOS or Android to save maps to your device.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorOffline => 'You need an internet connection to do this.';

  @override
  String get errorNetwork =>
      'Network error. Please check your connection and try again.';

  @override
  String get errorPermissionDenied => 'You do not have permission to do this.';

  @override
  String get errorEmailNotRegistered =>
      'This email is not registered. Please sign up first.';

  @override
  String get errorWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get errorInvalidCredentials =>
      'Invalid email or password. Please check your credentials and try again.';

  @override
  String get errorInvalidEmail => 'Invalid email address format.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorTooManyRequests =>
      'Too many failed attempts. Please try again later.';

  @override
  String get errorSignInNotAllowed =>
      'Sign in is not allowed. Please contact support.';

  @override
  String get errorEmailInUse =>
      'This email is already registered. Please sign in instead.';

  @override
  String get errorWeakPassword =>
      'Password is too weak. Please use a stronger password.';

  @override
  String get errorSignUpsDisabled =>
      'New sign-ups are currently disabled. Please contact support.';

  @override
  String get errorRecentLoginRequired =>
      'Please sign out and sign back in, then try again.';

  @override
  String get errorNotSignedIn => 'You are not signed in.';

  @override
  String get errorSignInFailed => 'Failed to sign in. Please try again.';

  @override
  String get errorSignUpFailed => 'Failed to create account. Please try again.';

  @override
  String get errorSignOutFailed => 'Failed to sign out. Please try again.';

  @override
  String get errorPasswordResetFailed => 'Failed to send password reset email.';

  @override
  String get errorProfileUpdateFailed =>
      'Failed to update profile. Please try again.';

  @override
  String get errorRoleChangeNotAllowed =>
      'This account cannot change its role here.';

  @override
  String get errorRoleChangeFailed =>
      'Failed to change role. Please try again.';

  @override
  String get errorLeadsTeamCannotStepDown =>
      'You lead an active team. Transfer leadership to another member from the team page before switching to team member.';

  @override
  String get errorLeadsTeamCannotDelete =>
      'You lead one or more active teams. Transfer leadership to another team leader, or close the team, before deleting your account.';

  @override
  String get errorAccountHasNoEmail =>
      'This account has no email address, so it cannot be verified for deletion.';

  @override
  String get errorDeleteAccountFailed =>
      'Failed to delete account. Please try again.';

  @override
  String get errorTeamNotFound => 'Team not found.';

  @override
  String get errorInvalidTeamCode =>
      'Invalid team code. Please check the code and try again.';

  @override
  String get errorAlreadyTeamMember => 'You are already a member of this team.';

  @override
  String get errorTeamNotJoinable =>
      'Could not join this team. It may be closed or full.';

  @override
  String get errorJoinTeamFailed => 'Failed to join team. Please try again.';

  @override
  String get errorCreateTeamFailed =>
      'Failed to create team. Please try again.';

  @override
  String get errorLoadTeamsFailed => 'Failed to load teams. Please try again.';

  @override
  String get errorUpdateTeamFailed =>
      'Failed to update team. Please try again.';

  @override
  String get errorLeaveTeamFailed => 'Failed to leave team. Please try again.';

  @override
  String get errorLeaderCannotLeave =>
      'The team leader cannot leave the team. Transfer leadership first.';

  @override
  String get errorNotTeamMember => 'This user is not a member of the team.';

  @override
  String get errorLeaderOnly => 'Only the team leader can do this.';

  @override
  String get errorLeaderOrAdminOnly =>
      'Only the team leader or an admin can do this.';

  @override
  String get errorCloseTeamFailed => 'Failed to close team. Please try again.';

  @override
  String get errorDeleteTeamFailed =>
      'Failed to delete team. Please try again.';

  @override
  String get errorLoadMembersFailed =>
      'Failed to load team members. Please try again.';

  @override
  String get errorCannotRemoveLeader =>
      'Cannot remove the team leader. Transfer leadership first.';

  @override
  String get errorRemoveMemberFailed =>
      'Failed to remove member. Please try again.';

  @override
  String get errorChangeProfessionFailed =>
      'Failed to change profession. Please try again.';

  @override
  String get errorNewLeaderNotEligible =>
      'Only members with a Team Leader account can become team leader.';

  @override
  String get errorTransferFailed =>
      'Failed to transfer leadership. Please try again.';

  @override
  String get errorTaskTitleRequired => 'Task title is required.';

  @override
  String get errorTaskTeamRequired => 'Task must be assigned to a team.';

  @override
  String get errorTaskCreateDenied =>
      'You cannot create tasks in this team. It may be closed, or you may no longer be a member.';

  @override
  String get errorCreateTaskFailed =>
      'Failed to create task. Please try again.';

  @override
  String get errorTaskNotFound => 'Task not found.';

  @override
  String get errorLoadTasksFailed => 'Failed to load tasks. Please try again.';

  @override
  String get errorUpdateTaskFailed =>
      'Failed to update task. Please try again.';

  @override
  String get errorTaskEditDenied =>
      'You do not have permission to edit this task.';

  @override
  String get errorStatusChangeNotAllowed =>
      'Only team leaders and admins can skip steps or reverse a task status.';

  @override
  String get errorDeleteTaskFailed =>
      'Failed to delete task. Please try again.';

  @override
  String get locationTurnedOff => 'Location is turned off in Settings';

  @override
  String get allowLocationInPhoneSettings =>
      'Allow location access for Kapok in your phone\'s settings first';
}
