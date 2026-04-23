import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
    Locale('en'),
  ];

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ];

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(localizations != null, 'AppLocalizations not found in context');
    return localizations!;
  }

  static const Map<String, Map<String, String>> _localizedValues = <String, Map<String, String>>{
    'en': <String, String>{
      'appTitle': 'MyEdu',
      'brandTagline': 'School platform',
      'settings': 'Settings',
      'language': 'Language',
      'theme': 'Appearance',
      'notifications': 'Notifications',
      'notificationsEnabled': 'Enable notifications',
      'notificationsDescription': 'Receive alerts and updates on this phone.',
      'testNotification': 'Send test notification',
      'notificationSent': 'Test notification sent.',
      'notificationPermissionGranted': 'Notification permission granted.',
      'notificationPermissionDenied': 'Notification permission was denied.',
      'notificationDisabled': 'Notifications are currently disabled.',
      'notificationPermissionPrompt': 'Allow notifications to receive alerts on your phone.',
      'remotePushStatus': 'Remote push is ready for Firebase integration.',
      'protectedByAuth': 'Protected by your school authentication service.',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'english': 'English',
      'french': 'Francais',
      'arabic': 'العربية',
      'preferences': 'Preferences',
      'settingsSubtitle': 'Personalize language, appearance, and notifications.',
      'languageSettingSubtitle': 'Choose the language used across the app.',
      'themeSettingSubtitle': 'Pick the appearance mode that fits this device best.',
      'logout': 'Logout',
      'save': 'Save',
      'loading': 'Loading...',
      'cancel': 'Cancel',
      'retry': 'Retry',
      'refresh': 'Refresh',
      'open': 'Open',
      'phone': 'Phone',
      'school': 'School',
      'schoolId': 'School ID',
      'sessionUnavailable': 'Session unavailable. Please sign in again.',
      'profile': 'Profile',
      'dashboard': 'Dashboard',
      'agenda': 'Agenda',
      'attendance': 'Attendance',
      'finance': 'Finance',
      'courses': 'Courses',
      'welcomeBack': 'Welcome back',
      'loginSubtitle': 'Sign in securely to access your school workspace, agenda, and updates.',
      'emailAddress': 'Email address',
      'emailHint': 'name@school.com',
      'password': 'Password',
      'passwordHint': 'Enter your password',
      'changePassword': 'Change password',
      'changePasswordSubtitle': 'Update your password securely for this account.',
      'currentPassword': 'Current password',
      'currentPasswordRequired': 'Current password is required.',
      'newPassword': 'New password',
      'newPasswordRequired': 'New password is required.',
      'newPasswordTooShort': 'Use at least 8 characters.',
      'confirmPassword': 'Confirm password',
      'confirmPasswordRequired': 'Password confirmation is required.',
      'passwordConfirmationMismatch': 'Passwords do not match.',
      'updatePassword': 'Update password',
      'passwordChangeSuccess': 'Password updated successfully.',
      'passwordChangeError': 'Unable to update your password right now.',
      'signIn': 'Sign in',
      'signInUnavailable': 'Unable to sign in right now. Please try again.',
      'emailRequired': 'Email is required.',
      'emailInvalid': 'Enter a valid email address.',
      'passwordRequired': 'Password is required.',
      'loadingAgenda': 'Loading agenda',
      'loadingAgendaMessage': 'Fetching the latest events from your school workspace.',
      'agendaUnavailable': 'Unable to load agenda',
      'agendaEmptyTitle': 'No agenda items yet',
      'agendaListSubtitle': 'Pull to refresh and keep school events synchronized.',
      'openAgenda': 'Open agenda',
      'latestAgendaUnavailable': 'Unable to load your latest agenda right now.',
      'nothingScheduledYet': 'Nothing scheduled yet',
      'datePending': 'Date pending',
      'atTimeSeparator': 'at',
      'itemsCount': '{count} items',
      'loadingNotifications': 'Loading notifications',
      'loadingNotificationsMessage': 'Syncing the latest alerts from your school workspace.',
      'notificationsUnavailable': 'Unable to load notifications',
      'notificationsEmptyTitle': 'No notifications yet',
      'notificationsEmptyMessage': 'New alerts, agenda changes, and school updates will appear here.',
      'unableToLoadNotificationsNow': 'Unable to load notifications right now.',
      'schoolInbox': 'School inbox',
      'unreadNotificationsSummary': '{unread} unread updates across {total} recent notifications.',
      'newLabel': 'New',
      'featurePreparing': '{title} is being prepared',
      'roleAccessReview': 'Role access review',
      'unsupportedMobileRole': 'Unsupported mobile role',
      'unsupportedRoleMessage':
          'The role "{role}" authenticated successfully, but it does not have a dedicated mobile dashboard mapped yet.',
      'noUserLoaded': 'No user loaded.',
      'dashboardUnavailable': 'Dashboard unavailable',
      'dashboardUnavailableMessage': 'No live dashboard data was returned for this account.',
      'unableToLoadDashboard': 'Unable to load dashboard',
      'unableToLoadWorkspace': 'Unable to load your workspace right now.',
      'liveOverview': 'Live overview',
      'realtimeDataFallback': 'Real-time data from your authenticated workspace.',
      'childrenSection': 'Children',
      'childrenSectionSubtitle': 'Linked student profiles with live classroom and attendance context.',
      'studentProfileSection': 'Student profile',
      'studentProfileSubtitle': 'Current classroom, attendance, and performance summary.',
      'recentNotifications': 'Recent notifications',
      'recentNotificationsSubtitle': 'Latest messages from the real backend notification feed.',
      'openInbox': 'Open inbox',
      'noRecentNotifications': 'No recent notifications available for this account yet.',
      'noGradesYet': 'No grades yet',
      'noAttendanceRecorded': 'No attendance recorded yet',
      'classroomNotAssigned': 'Classroom not assigned yet',
      'agendaComingNext': 'Agenda coming next',
      'agendaComingNextMessage':
          'This role does not have a dedicated mobile agenda feed yet. The authenticated workspace, profile, and live notifications remain available now.',
      'accountStatus': 'Account status',
      'accountStatusMessage':
          'Your account is connected to the live MyEdu backend. Language, theme, agenda, and notifications continue to use the same authenticated token flow.',
      'familyOverviewFor': 'Family overview for {name}',
      'familyOverviewSubtitle':
          'Track your children, school alerts, and the next actions from one live workspace.',
      'readyForToday': 'Ready for today, {name}',
      'studentOverviewSubtitle':
          'Stay organized with your schedule, alerts, and current academic context.',
      'welcomeBackName': 'Welcome back, {name}',
      'defaultRoleSubtitle':
          'Use live school data, recent notifications, and your account profile from one authenticated workspace.',
      'upcomingFamilyAgenda': 'Upcoming family agenda',
      'upcomingAgenda': 'Upcoming agenda',
      'parentAgendaTitle': 'Parent Agenda',
      'parentAgendaEmpty': 'No upcoming agenda items for your children right now.',
      'studentAgendaTitle': 'Student Agenda',
      'studentAgendaEmpty': 'No upcoming agenda items for your class right now.',
      'adminDashboard': 'Admin Dashboard',
      'adminWorkspaceTitle': 'School administration workspace',
      'adminWorkspaceSubtitle':
          'Monitor users, finance activity, approvals, and operational signals from the live backend.',
      'adminSpace': 'Admin space',
      'globalAdmin': 'Global admin',
      'directorDashboard': 'Director Dashboard',
      'directorWorkspaceTitle': 'School leadership overview',
      'directorWorkspaceSubtitle':
          'Track school-wide attendance, classroom activity, and faculty follow-up from one live dashboard.',
      'directorSpace': 'Director space',
      'teacherDashboard': 'Teacher Dashboard',
      'teacherWorkspaceTitle': 'Teaching workspace',
      'teacherWorkspaceSubtitle':
          'See assigned classes, pending attendance work, recent sessions, and timetable data from the real platform.',
      'teacherSpace': 'Teacher space',
      'schoolLifeDashboard': 'School Life Dashboard',
      'schoolLifeWorkspaceTitle': 'School life operations',
      'schoolLifeWorkspaceSubtitle':
          'Follow attendance incidents, pickup operations, and weekly monitoring data already present in the platform.',
      'schoolLifeSpace': 'School life',
      'parentDashboard': 'Parent Dashboard',
      'parentAppointmentsTitle': 'Appointments',
      'parentAppointmentsSubtitle': 'Request a school rendez-vous and follow its latest status.',
      'appointmentTopicLabel': 'Topic or title',
      'appointmentPreferredDateLabel': 'Preferred date and time',
      'appointmentPickDateHint': 'Choose a preferred slot',
      'appointmentChildLabel': 'Concerned child',
      'appointmentNoSpecificChild': 'No specific child',
      'appointmentPhoneLabel': 'Phone number',
      'appointmentDetailsLabel': 'Details',
      'appointmentRequestAction': 'Send request',
      'appointmentRequestSuccess': 'Appointment request sent successfully.',
      'appointmentHistoryTitle': 'Request history',
      'appointmentNoHistory': 'No rendez-vous requests yet.',
      'appointmentLoadError': 'Unable to load appointments right now.',
      'appointmentSubmitError': 'Unable to send the rendez-vous request right now.',
      'appointmentValidationMessage': 'Add a title and choose a preferred date.',
      'newsTitle': 'School News',
      'newsQuickActionSubtitle': 'Read the latest school updates and announcements.',
      'newsLoadingMessage': 'Loading the latest school news for your workspace.',
      'newsEmptyTitle': 'No news yet',
      'newsEmptyMessage': 'Published school announcements will appear here.',
      'newsLoadError': 'Unable to load school news right now.',
      'newsPinnedLabel': 'Pinned',
      'newsSchoolAudience': 'Whole school',
      'updateAvailableTitle': 'Update available',
      'updateAvailableMessage': 'A newer version of the app is available.',
      'updateRequiredTitle': 'Update required',
      'updateRequiredMessage': 'Please update the app to continue.',
      'updateNow': 'Update now',
      'updateLater': 'Later',
      'updateLinkUnavailable': 'No update link is configured yet.',
      'transportTitle': 'Transport',
      'transportSubtitle': 'Check the assigned route, schedule, vehicle, and driver details.',
      'transportLoadingMessage': 'Loading transport assignment details.',
      'transportEmptyMessage': 'No active transport assignment is available right now.',
      'transportLoadError': 'Unable to load transport details right now.',
      'transportActiveLabel': 'Active',
      'transportInactiveLabel': 'Inactive',
      'transportRouteLabel': 'Route',
      'transportScheduleLabel': 'Schedule',
      'transportVehicleLabel': 'Vehicle',
      'transportDriverLabel': 'Driver',
      'transportPickupPointLabel': 'Pickup point',
      'documentsTitle': 'Documents',
      'documentsSubtitle': 'Open school files shared with your role or classroom.',
      'documentsLoadingMessage': 'Loading your available documents.',
      'documentsEmptyMessage': 'No shared documents are available right now.',
      'documentsLoadError': 'Unable to load documents right now.',
      'behaviorNotesTitle': 'Behavior notes',
      'behaviorNotesSubtitle': 'Read the remarks and school-life notes shared with the family.',
      'behaviorNotesLoadingMessage': 'Loading school-life notes.',
      'behaviorNotesEmptyMessage': 'No visible behavior notes were shared yet.',
      'behaviorNotesLoadError': 'Unable to load behavior notes right now.',
      'parentSpace': 'Parent space',
      'studentDashboard': 'Student Dashboard',
      'studentSpace': 'Student space',
      'appTitleWithRealtime': 'Real-time data from {school}.',
      'sectionItemFallback': 'Item',
      'schoolLifeOperations': 'School life operations',
      'schoolLifeOperationsSubtitle': 'Monitor scans, pickup requests, student follow-up, and behavior updates from one operational screen.',
      'scanAttendance': 'Scan attendance',
      'scanAttendanceSubtitle': 'Submit a student QR or card code using the same backend rules as the web platform.',
      'recentScans': 'Recent scans',
      'recentScansSubtitle': 'Latest attendance scans recorded today.',
      'pickupRequestsTitle': 'Pickup requests',
      'pickupRequestsSubtitle': 'Review pending and approved pickup operations.',
      'behaviorFollowUpTitle': 'Behavior follow-up',
      'behaviorFollowUpSubtitle': 'Recent discipline and behavior notes from school life.',
      'studentsFollowUpTitle': 'Students to follow up',
      'studentsFollowUpSubtitle': 'Students currently needing closer attendance or behavior monitoring.',
      'approve': 'Approve',
      'reject': 'Reject',
      'complete': 'Complete',
      'scanCodeLabel': 'Student code',
      'scanCodeHint': 'Enter the QR or card code',
      'scanSubmit': 'Submit scan',
      'scanLatestResult': 'Latest scan result',
      'scanSuccess': 'Scan recorded successfully.',
      'scanFailed': 'Scan failed.',
      'scanCameraTitle': 'Live camera scan',
      'scanCameraInstruction': 'Place the student QR or card code inside the frame. The app sends the scanned value to the existing attendance endpoint.',
      'scanCameraReady': 'Camera is ready to scan',
      'scanCameraPaused': 'Camera paused',
      'scanCameraPermissionDenied': 'Camera permission was denied. You can still enter the code manually below.',
      'scanCameraUnavailable': 'Camera scanning is unavailable on this device right now. Manual entry is still available.',
      'scanSubmitting': 'Submitting scan to the school platform...',
      'scanReadyMessage': 'Use the camera or the manual field below to submit the next attendance scan.',
      'teacherTools': 'Teacher tools',
      'teacherToolsSubtitle': 'Quick access to attendance scan and classroom follow-up.',
      'presentTodayLabel': 'Present today',
      'absentTodayLabel': 'Absent today',
      'lateTodayLabel': 'Late today',
      'pendingPickupsLabel': 'Pending pickups',
      'absencesLabel': 'Absences',
      'behaviorLabel': 'Behavior',
      'gradesLabel': 'Grades',
      'checkInShort': 'IN',
      'checkOutShort': 'OUT',
      'messages': 'Messages',
      'homeworkHistoryTitle': 'Homework',
      'homeworkHistorySubtitle': 'Recent and pending homework from the live school platform.',
      'homeworkDetailTitle': 'Homework details',
      'homeworkEmptyTitle': 'No homework yet',
      'homeworkEmptyMessage': 'Homework published by your school will appear here.',
      'homeworkUnableToLoad': 'Unable to load homework right now.',
      'homeworkUnavailableMessage': 'This homework is no longer available.',
      'homeworkDueDate': 'Due',
      'homeworkTeacher': 'Teacher',
      'homeworkClassroom': 'Classroom',
      'homeworkSubject': 'Subject',
      'homeworkInstructions': 'Instructions',
      'homeworkAttachments': 'Attachments',
      'homeworkAffectedChildren': 'Children concerned',
      'homeworkNoDescription': 'No additional instructions were provided for this homework.',
      'homeworkAllFilter': 'All',
      'homeworkPendingFilter': 'Pending',
      'homeworkRecentFilter': 'Recent',
      'loadingMessages': 'Loading messages',
      'loadingMessagesMessage': 'Syncing your latest conversations from the school platform.',
      'messagesEmptyTitle': 'No conversations yet',
      'messagesEmptyMessage': 'Your school conversations will appear here when messages are available.',
      'messagesInboxSubtitle': 'Latest school conversations and unread replies.',
      'messageReplyLabel': 'Reply',
      'messageReplyHint': 'Write your reply here',
      'messageSendReply': 'Send reply',
      'messageReplyUnavailable': 'Replies are not available in this conversation.',
      'messageThreadUnavailable': 'Unable to load this conversation right now.',
      'messageReplySent': 'Reply sent.',
      'messagePendingApproval': 'Pending admin approval before the recipient can see it.',
      'messageComposeTitle': 'New conversation',
      'messageComposeSubtitle': 'Start a conversation using the same recipient rules as the school platform.',
      'messageComposeLoading': 'Loading available recipients...',
      'messageComposeUnavailable': 'Conversation composer unavailable',
      'messageComposeNoRecipients': 'No eligible recipients are available for this account right now.',
      'messageComposeRoleUnavailable': 'This role can read messages on mobile, but starting new conversations is not available here.',
      'messageComposeSubject': 'Subject',
      'messageComposeSubjectHint': 'Short summary of your message',
      'messageComposeBody': 'Message',
      'messageComposeBodyHint': 'Write your message here',
      'messageComposeSend': 'Send message',
      'messageComposeSent': 'Conversation started.',
      'messageComposeBodyValidation': 'Please enter at least 5 characters.',
      'messageComposeRecipientValidation': 'Please choose at least one recipient.',
      'messageComposeClassrooms': 'Classes',
      'messageComposeClassroomsSubtitle': 'Send one message to a full classroom.',
      'messageComposeParents': 'Parents',
      'messageComposeParentsSubtitle': 'Choose one or more parents.',
      'messageComposeStaff': 'Staff',
      'messageComposeStaffSubtitle': 'Teachers and leadership contacts allowed by the platform.',
      'messageComposeRecipients': 'Recipients',
      'messageComposeRecipientsSubtitle': 'Choose one approved school contact.',
      'quickActions': 'Quick actions',
      'todayFocus': 'Today focus',
      'recentActivity': 'Recent activity',
      'messagesFilterAll': 'All',
      'messagesFilterUnread': 'Unread',
      'messagesFilterMessages': 'Messages',
      'messagesFilterSchool': 'School',
      'markRead': 'Mark read',
      'permissionCenterTitle': 'Complete your setup',
      'permissionCenterSubtitle': 'Enable the permissions that make MyEdu more useful on this phone.',
      'permissionNotificationTitle': 'Stay on top of school updates',
      'permissionNotificationSubtitle': 'Allow notifications for agenda changes, messages, alerts, and approvals.',
      'permissionCameraTitle': 'Scan faster with camera access',
      'permissionCameraSubtitle': 'Camera access enables QR and card scanning for attendance workflows.',
      'permissionOpenSettings': 'Open settings',
      'permissionMaybeLater': 'Maybe later',
      'permissionContinue': 'Continue',
      'permissionActivate': 'Enable',
      'permissionEnabledStatus': 'Enabled',
      'permissionNeedsAttentionStatus': 'Needs attention',
      'permissionDeniedStatus': 'Permission denied',
      'permissionPermanentlyDeniedStatus': 'Enable from settings',
      'permissionNotificationsReady': 'Notifications are active on this phone.',
      'permissionNotificationsDeniedHelp': 'You can retry now or continue and enable them later from settings.',
      'permissionNotificationsPermanentlyDeniedHelp': 'Android is blocking this permission. Open system settings to enable notifications.',
      'permissionCameraReady': 'Camera access is active for secure scanning.',
      'permissionCameraDeniedHelp': 'You can retry now. Manual code entry still works in the scan screen.',
      'permissionCameraPermanentlyDeniedHelp': 'Android is blocking camera access. Open settings if you want to enable scanning.',
      'cameraReadyHelp': 'Camera access is ready for secure attendance scans.',
    },
    'fr': <String, String>{
      'appTitle': 'MyEdu',
      'brandTagline': 'Plateforme scolaire',
      'settings': 'Parametres',
      'language': 'Langue',
      'theme': 'Apparence',
      'notifications': 'Notifications',
      'notificationsEnabled': 'Activer les notifications',
      'notificationsDescription': 'Recevez les alertes et mises a jour sur ce telephone.',
      'testNotification': 'Envoyer une notification de test',
      'notificationSent': 'Notification de test envoyee.',
      'notificationPermissionGranted': 'Permission de notification accordee.',
      'notificationPermissionDenied': 'La permission des notifications a ete refusee.',
      'notificationDisabled': 'Les notifications sont actuellement desactivees.',
      'notificationPermissionPrompt': 'Autorisez les notifications pour recevoir les alertes sur votre telephone.',
      'remotePushStatus': 'La base des notifications push est prete pour l integration Firebase.',
      'protectedByAuth': 'Protege par le service d authentification de votre etablissement.',
      'light': 'Clair',
      'dark': 'Sombre',
      'system': 'Systeme',
      'english': 'English',
      'french': 'Francais',
      'arabic': 'العربية',
      'preferences': 'Preferences',
      'settingsSubtitle': 'Personnalisez la langue, l apparence et les notifications.',
      'languageSettingSubtitle': 'Choisissez la langue utilisee dans toute l application.',
      'themeSettingSubtitle': 'Choisissez le mode d affichage le plus adapte a ce telephone.',
      'logout': 'Deconnexion',
      'save': 'Enregistrer',
      'loading': 'Chargement...',
      'cancel': 'Annuler',
      'retry': 'Reessayer',
      'refresh': 'Actualiser',
      'open': 'Ouvrir',
      'phone': 'Telephone',
      'school': 'Ecole',
      'schoolId': 'ID ecole',
      'sessionUnavailable': 'Session indisponible. Veuillez vous reconnecter.',
      'profile': 'Profil',
      'dashboard': 'Tableau de bord',
      'agenda': 'Agenda',
      'attendance': 'Presence',
      'finance': 'Finance',
      'courses': 'Cours',
      'welcomeBack': 'Bon retour',
      'loginSubtitle': 'Connectez-vous en toute securite pour acceder a votre espace scolaire, agenda et mises a jour.',
      'emailAddress': 'Adresse email',
      'emailHint': 'nom@ecole.com',
      'password': 'Mot de passe',
      'passwordHint': 'Entrez votre mot de passe',
      'changePassword': 'Changer le mot de passe',
      'changePasswordSubtitle': 'Mettez a jour le mot de passe de ce compte en toute securite.',
      'currentPassword': 'Mot de passe actuel',
      'currentPasswordRequired': 'Le mot de passe actuel est obligatoire.',
      'newPassword': 'Nouveau mot de passe',
      'newPasswordRequired': 'Le nouveau mot de passe est obligatoire.',
      'newPasswordTooShort': 'Utilisez au moins 8 caracteres.',
      'confirmPassword': 'Confirmer le mot de passe',
      'confirmPasswordRequired': 'La confirmation du mot de passe est obligatoire.',
      'passwordConfirmationMismatch': 'Les mots de passe ne correspondent pas.',
      'updatePassword': 'Mettre a jour le mot de passe',
      'passwordChangeSuccess': 'Mot de passe mis a jour avec succes.',
      'passwordChangeError': 'Impossible de mettre a jour le mot de passe pour le moment.',
      'signIn': 'Se connecter',
      'signInUnavailable': 'Impossible de se connecter pour le moment. Veuillez reessayer.',
      'emailRequired': 'L email est obligatoire.',
      'emailInvalid': 'Entrez une adresse email valide.',
      'passwordRequired': 'Le mot de passe est obligatoire.',
      'loadingAgenda': 'Chargement de l agenda',
      'loadingAgendaMessage': 'Recuperation des evenements de votre espace scolaire.',
      'agendaUnavailable': 'Impossible de charger l agenda',
      'agendaEmptyTitle': 'Aucun element dans l agenda',
      'agendaListSubtitle': 'Tirez pour actualiser et synchroniser les evenements scolaires.',
      'openAgenda': 'Ouvrir l agenda',
      'latestAgendaUnavailable': 'Impossible de charger votre agenda recent pour le moment.',
      'nothingScheduledYet': 'Rien de prevu pour le moment',
      'datePending': 'Date en attente',
      'atTimeSeparator': 'a',
      'itemsCount': '{count} elements',
      'loadingNotifications': 'Chargement des notifications',
      'loadingNotificationsMessage': 'Synchronisation des dernieres alertes de votre espace scolaire.',
      'notificationsUnavailable': 'Impossible de charger les notifications',
      'notificationsEmptyTitle': 'Aucune notification',
      'notificationsEmptyMessage': 'Les nouvelles alertes, changements d agenda et mises a jour apparaitront ici.',
      'unableToLoadNotificationsNow': 'Impossible de charger les notifications pour le moment.',
      'schoolInbox': 'Boite scolaire',
      'unreadNotificationsSummary': '{unread} mises a jour non lues sur {total} notifications recentes.',
      'newLabel': 'Nouveau',
      'featurePreparing': '{title} est en preparation',
      'roleAccessReview': 'Verification du role',
      'unsupportedMobileRole': 'Role mobile non pris en charge',
      'unsupportedRoleMessage':
          'Le role "{role}" a bien ete authentifie, mais aucun tableau de bord mobile dedie n est encore configure.',
      'noUserLoaded': 'Aucun utilisateur charge.',
      'dashboardUnavailable': 'Tableau de bord indisponible',
      'dashboardUnavailableMessage': 'Aucune donnee temps reel n a ete retournee pour ce compte.',
      'unableToLoadDashboard': 'Impossible de charger le tableau de bord',
      'unableToLoadWorkspace': 'Impossible de charger votre espace pour le moment.',
      'liveOverview': 'Vue en direct',
      'realtimeDataFallback': 'Donnees en temps reel depuis votre espace authentifie.',
      'childrenSection': 'Enfants',
      'childrenSectionSubtitle': 'Profils eleves lies avec contexte de classe et de presence.',
      'studentProfileSection': 'Profil eleve',
      'studentProfileSubtitle': 'Classe actuelle, presence et resume de performance.',
      'recentNotifications': 'Notifications recentes',
      'recentNotificationsSubtitle': 'Derniers messages du flux de notifications reel.',
      'openInbox': 'Ouvrir la boite',
      'noRecentNotifications': 'Aucune notification recente disponible pour ce compte.',
      'noGradesYet': 'Aucune note pour le moment',
      'noAttendanceRecorded': 'Aucune presence enregistree',
      'classroomNotAssigned': 'Classe non attribuee',
      'agendaComingNext': 'Agenda a venir',
      'agendaComingNextMessage':
          'Ce role ne dispose pas encore d un flux agenda mobile dedie. L espace authentifie, le profil et les notifications restent disponibles.',
      'accountStatus': 'Etat du compte',
      'accountStatusMessage':
          'Votre compte est connecte au backend MyEdu. La langue, le theme, l agenda et les notifications utilisent toujours le meme flux de jeton.',
      'familyOverviewFor': 'Vue famille pour {name}',
      'familyOverviewSubtitle':
          'Suivez vos enfants, les alertes scolaires et les prochaines actions depuis un espace en direct.',
      'readyForToday': 'Pret pour aujourd hui, {name}',
      'studentOverviewSubtitle':
          'Restez organise avec votre planning, vos alertes et votre contexte academique actuel.',
      'welcomeBackName': 'Bon retour, {name}',
      'defaultRoleSubtitle':
          'Utilisez les donnees scolaires en direct, les notifications recentes et votre profil depuis un espace authentifie.',
      'upcomingFamilyAgenda': 'Agenda famille a venir',
      'upcomingAgenda': 'Agenda a venir',
      'parentAgendaTitle': 'Agenda parent',
      'parentAgendaEmpty': 'Aucun element a venir pour vos enfants pour le moment.',
      'studentAgendaTitle': 'Agenda eleve',
      'studentAgendaEmpty': 'Aucun element a venir pour votre classe pour le moment.',
      'adminDashboard': 'Tableau admin',
      'adminWorkspaceTitle': 'Espace administration scolaire',
      'adminWorkspaceSubtitle':
          'Suivez utilisateurs, finance, validations et signaux operationnels depuis le backend reel.',
      'adminSpace': 'Espace admin',
      'globalAdmin': 'Admin global',
      'directorDashboard': 'Tableau directeur',
      'directorWorkspaceTitle': 'Vue direction de l etablissement',
      'directorWorkspaceSubtitle':
          'Suivez la presence, l activite des classes et le suivi des enseignants depuis un tableau en direct.',
      'directorSpace': 'Espace direction',
      'teacherDashboard': 'Tableau enseignant',
      'teacherWorkspaceTitle': 'Espace enseignant',
      'teacherWorkspaceSubtitle':
          'Consultez classes attribuees, presence en attente, sessions recentes et emploi du temps reel.',
      'teacherSpace': 'Espace enseignant',
      'schoolLifeDashboard': 'Tableau vie scolaire',
      'schoolLifeWorkspaceTitle': 'Operations de vie scolaire',
      'schoolLifeWorkspaceSubtitle':
          'Suivez incidents de presence, operations de sortie et supervision hebdomadaire deja presente dans la plateforme.',
      'schoolLifeSpace': 'Vie scolaire',
      'parentDashboard': 'Tableau parent',
      'parentAppointmentsTitle': 'Rendez-vous',
      'parentAppointmentsSubtitle': 'Demandez un rendez-vous et suivez son statut dans le flux reel.',
      'appointmentTopicLabel': 'Sujet ou titre',
      'appointmentPreferredDateLabel': 'Date et heure souhaitees',
      'appointmentPickDateHint': 'Choisir un horaire',
      'appointmentChildLabel': 'Enfant concerne',
      'appointmentNoSpecificChild': 'Aucun enfant specifique',
      'appointmentPhoneLabel': 'Telephone',
      'appointmentDetailsLabel': 'Details',
      'appointmentRequestAction': 'Envoyer la demande',
      'appointmentRequestSuccess': 'Demande de rendez-vous envoyee.',
      'appointmentHistoryTitle': 'Historique des demandes',
      'appointmentNoHistory': 'Aucune demande de rendez-vous pour le moment.',
      'appointmentLoadError': 'Impossible de charger les rendez-vous pour le moment.',
      'appointmentSubmitError': 'Impossible d envoyer la demande de rendez-vous pour le moment.',
      'appointmentValidationMessage': 'Ajoutez un titre et choisissez une date souhaitee.',
      'newsTitle': 'Actualites',
      'newsQuickActionSubtitle': 'Consultez les dernieres annonces et informations de l ecole.',
      'newsLoadingMessage': 'Chargement des actualites de votre etablissement.',
      'newsEmptyTitle': 'Aucune actualite',
      'newsEmptyMessage': 'Les publications de l ecole apparaitront ici.',
      'newsLoadError': 'Impossible de charger les actualites pour le moment.',
      'newsPinnedLabel': 'Epinglee',
      'newsSchoolAudience': 'Toute l ecole',
      'updateAvailableTitle': 'Mise a jour disponible',
      'updateAvailableMessage': 'Une nouvelle version de l application est disponible.',
      'updateRequiredTitle': 'Mise a jour requise',
      'updateRequiredMessage': 'Veuillez mettre a jour l application pour continuer.',
      'updateNow': 'Mettre a jour',
      'updateLater': 'Plus tard',
      'updateLinkUnavailable': 'Aucun lien de mise a jour n est configure pour le moment.',
      'transportTitle': 'Transport',
      'transportSubtitle': 'Consultez la route, l horaire, le vehicule et le conducteur affectes.',
      'transportLoadingMessage': 'Chargement des informations de transport.',
      'transportEmptyMessage': 'Aucune affectation transport active pour le moment.',
      'transportLoadError': 'Impossible de charger les informations de transport.',
      'transportActiveLabel': 'Actif',
      'transportInactiveLabel': 'Inactif',
      'transportRouteLabel': 'Route',
      'transportScheduleLabel': 'Horaire',
      'transportVehicleLabel': 'Vehicule',
      'transportDriverLabel': 'Conducteur',
      'transportPickupPointLabel': 'Point de ramassage',
      'documentsTitle': 'Documents',
      'documentsSubtitle': 'Ouvrez les fichiers partages avec votre role ou votre classe.',
      'documentsLoadingMessage': 'Chargement des documents disponibles.',
      'documentsEmptyMessage': 'Aucun document partage n est disponible pour le moment.',
      'documentsLoadError': 'Impossible de charger les documents pour le moment.',
      'behaviorNotesTitle': 'Remarques vie scolaire',
      'behaviorNotesSubtitle': 'Consultez les remarques et suivis comportementaux visibles.',
      'behaviorNotesLoadingMessage': 'Chargement des remarques vie scolaire.',
      'behaviorNotesEmptyMessage': 'Aucune remarque visible n a encore ete partagee.',
      'behaviorNotesLoadError': 'Impossible de charger les remarques vie scolaire.',
      'parentSpace': 'Espace parent',
      'studentDashboard': 'Tableau eleve',
      'studentSpace': 'Espace eleve',
      'appTitleWithRealtime': 'Donnees en temps reel depuis {school}.',
      'sectionItemFallback': 'Element',
      'schoolLifeOperations': 'Operations vie scolaire',
      'schoolLifeOperationsSubtitle': 'Suivez les scans, demandes de recuperation, eleves a suivre et remarques depuis un seul ecran.',
      'scanAttendance': 'Scanner la presence',
      'scanAttendanceSubtitle': 'Envoyez un code QR ou carte avec les memes regles metier que la plateforme web.',
      'recentScans': 'Scans recents',
      'recentScansSubtitle': 'Derniers pointages enregistres aujourd hui.',
      'pickupRequestsTitle': 'Demandes de recuperation',
      'pickupRequestsSubtitle': 'Examinez les demandes en attente et approuvees.',
      'behaviorFollowUpTitle': 'Suivi du comportement',
      'behaviorFollowUpSubtitle': 'Dernieres remarques disciplinaires et de comportement.',
      'studentsFollowUpTitle': 'Eleves a suivre',
      'studentsFollowUpSubtitle': 'Eleves necessitant un suivi plus attentif.',
      'approve': 'Approuver',
      'reject': 'Rejeter',
      'complete': 'Cloturer',
      'scanCodeLabel': 'Code eleve',
      'scanCodeHint': 'Saisissez le code QR ou carte',
      'scanSubmit': 'Envoyer le scan',
      'scanLatestResult': 'Dernier resultat du scan',
      'scanSuccess': 'Scan enregistre avec succes.',
      'scanFailed': 'Le scan a echoue.',
      'scanCameraTitle': 'Scan camera en direct',
      'scanCameraInstruction': 'Placez le QR ou le code carte de l eleve dans le cadre. L application envoie ensuite la valeur au pointage existant.',
      'scanCameraReady': 'La camera est prete',
      'scanCameraPaused': 'Camera en pause',
      'scanCameraPermissionDenied': 'La permission camera a ete refusee. Vous pouvez toujours saisir le code manuellement ci-dessous.',
      'scanCameraUnavailable': 'Le scan camera est indisponible sur cet appareil pour le moment. La saisie manuelle reste disponible.',
      'scanSubmitting': 'Envoi du scan vers la plateforme scolaire...',
      'scanReadyMessage': 'Utilisez la camera ou le champ manuel ci-dessous pour envoyer le prochain scan de presence.',
      'teacherTools': 'Outils enseignant',
      'teacherToolsSubtitle': 'Acces rapide au scan de presence et au suivi de classe.',
      'presentTodayLabel': 'Presents aujourd hui',
      'absentTodayLabel': 'Absents aujourd hui',
      'lateTodayLabel': 'Retards aujourd hui',
      'pendingPickupsLabel': 'Recuperations en attente',
      'absencesLabel': 'Absences',
      'behaviorLabel': 'Comportement',
      'gradesLabel': 'Notes',
      'checkInShort': 'ENT',
      'checkOutShort': 'SOR',
      'messages': 'Messages',
      'homeworkHistoryTitle': 'Devoirs',
      'homeworkHistorySubtitle': 'Devoirs recents et en attente depuis la plateforme scolaire.',
      'homeworkDetailTitle': 'Detail du devoir',
      'homeworkEmptyTitle': 'Aucun devoir',
      'homeworkEmptyMessage': 'Les devoirs publies par votre ecole apparaitront ici.',
      'homeworkUnableToLoad': 'Impossible de charger les devoirs pour le moment.',
      'homeworkUnavailableMessage': 'Ce devoir n est plus disponible.',
      'homeworkDueDate': 'Echeance',
      'homeworkTeacher': 'Enseignant',
      'homeworkClassroom': 'Classe',
      'homeworkSubject': 'Matiere',
      'homeworkInstructions': 'Consignes',
      'homeworkAttachments': 'Pieces jointes',
      'homeworkAffectedChildren': 'Enfants concernes',
      'homeworkNoDescription': 'Aucune consigne supplementaire n a ete fournie pour ce devoir.',
      'homeworkAllFilter': 'Tout',
      'homeworkPendingFilter': 'En attente',
      'homeworkRecentFilter': 'Recents',
      'loadingMessages': 'Chargement des messages',
      'loadingMessagesMessage': 'Synchronisation des dernieres conversations depuis la plateforme scolaire.',
      'messagesEmptyTitle': 'Aucune conversation',
      'messagesEmptyMessage': 'Vos conversations scolaires apparaitront ici lorsqu elles seront disponibles.',
      'messagesInboxSubtitle': 'Dernieres conversations scolaires et reponses non lues.',
      'messageReplyLabel': 'Repondre',
      'messageReplyHint': 'Ecrivez votre reponse ici',
      'messageSendReply': 'Envoyer la reponse',
      'messageReplyUnavailable': 'Les reponses ne sont pas disponibles dans cette conversation.',
      'messageThreadUnavailable': 'Impossible de charger cette conversation pour le moment.',
      'messageReplySent': 'Reponse envoyee.',
      'messagePendingApproval': 'En attente de validation admin avant affichage au destinataire.',
      'messageComposeTitle': 'Nouvelle conversation',
      'messageComposeSubtitle': 'Demarrez une conversation en respectant les memes regles de destinataires que la plateforme scolaire.',
      'messageComposeLoading': 'Chargement des destinataires disponibles...',
      'messageComposeUnavailable': 'Redaction indisponible',
      'messageComposeNoRecipients': 'Aucun destinataire eligible n est disponible pour ce compte pour le moment.',
      'messageComposeRoleUnavailable': 'Ce role peut lire les messages sur mobile, mais ne peut pas demarrer une nouvelle conversation ici.',
      'messageComposeSubject': 'Sujet',
      'messageComposeSubjectHint': 'Resume court du message',
      'messageComposeBody': 'Message',
      'messageComposeBodyHint': 'Ecrivez votre message ici',
      'messageComposeSend': 'Envoyer le message',
      'messageComposeSent': 'Conversation demarree.',
      'messageComposeBodyValidation': 'Veuillez saisir au moins 5 caracteres.',
      'messageComposeRecipientValidation': 'Veuillez choisir au moins un destinataire.',
      'messageComposeClassrooms': 'Classes',
      'messageComposeClassroomsSubtitle': 'Envoyer un message a une classe complete.',
      'messageComposeParents': 'Parents',
      'messageComposeParentsSubtitle': 'Choisissez un ou plusieurs parents.',
      'messageComposeStaff': 'Personnel',
      'messageComposeStaffSubtitle': 'Enseignants et direction autorises par la plateforme.',
      'messageComposeRecipients': 'Destinataires',
      'messageComposeRecipientsSubtitle': 'Choisissez un contact scolaire autorise.',
      'quickActions': 'Actions rapides',
      'todayFocus': 'Priorites du jour',
      'recentActivity': 'Activite recente',
      'messagesFilterAll': 'Tout',
      'messagesFilterUnread': 'Non lus',
      'messagesFilterMessages': 'Messages',
      'messagesFilterSchool': 'Ecole',
      'markRead': 'Marquer lu',
      'permissionCenterTitle': 'Finalisez votre configuration',
      'permissionCenterSubtitle': 'Activez les autorisations utiles pour profiter pleinement de MyEdu sur ce telephone.',
      'permissionNotificationTitle': 'Restez informe des mises a jour',
      'permissionNotificationSubtitle': 'Autorisez les notifications pour les messages, alertes, changements d agenda et validations.',
      'permissionCameraTitle': 'Scannez plus vite avec la camera',
      'permissionCameraSubtitle': 'L acces camera active le scan QR et carte pour les workflows de presence.',
      'permissionOpenSettings': 'Ouvrir les reglages',
      'permissionMaybeLater': 'Plus tard',
      'permissionContinue': 'Continuer',
      'permissionActivate': 'Activer',
      'permissionEnabledStatus': 'Active',
      'permissionNeedsAttentionStatus': 'A verifier',
      'permissionDeniedStatus': 'Autorisation refusee',
      'permissionPermanentlyDeniedStatus': 'Activer dans les reglages',
      'permissionNotificationsReady': 'Les notifications sont actives sur ce telephone.',
      'permissionNotificationsDeniedHelp': 'Vous pouvez reessayer maintenant ou continuer et les activer plus tard dans les reglages.',
      'permissionNotificationsPermanentlyDeniedHelp': 'Android bloque cette autorisation. Ouvrez les reglages systeme pour activer les notifications.',
      'permissionCameraReady': 'L acces camera est actif pour les scans securises.',
      'permissionCameraDeniedHelp': 'Vous pouvez reessayer maintenant. La saisie manuelle reste disponible dans l ecran de scan.',
      'permissionCameraPermanentlyDeniedHelp': 'Android bloque l acces camera. Ouvrez les reglages si vous souhaitez activer le scan.',
      'cameraReadyHelp': 'L acces camera est pret pour les scans de presence securises.',
    },
    'ar': <String, String>{
      'appTitle': 'MyEdu',
      'brandTagline': 'منصة مدرسية',
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'theme': 'المظهر',
      'notifications': 'الإشعارات',
      'notificationsEnabled': 'تفعيل الإشعارات',
      'notificationsDescription': 'استقبل التنبيهات والتحديثات على هذا الهاتف.',
      'testNotification': 'إرسال إشعار تجريبي',
      'notificationSent': 'تم إرسال الإشعار التجريبي.',
      'notificationPermissionGranted': 'تم منح إذن الإشعارات.',
      'notificationPermissionDenied': 'تم رفض إذن الإشعارات.',
      'notificationDisabled': 'الإشعارات معطلة حاليا.',
      'notificationPermissionPrompt': 'اسمح بالإشعارات لاستقبال التنبيهات على هاتفك.',
      'remotePushStatus': 'البنية الأساسية للإشعارات الفورية جاهزة لربط Firebase.',
      'protectedByAuth': 'محمي بخدمة المصادقة الخاصة بمؤسستك التعليمية.',
      'light': 'فاتح',
      'dark': 'داكن',
      'system': 'النظام',
      'english': 'English',
      'french': 'Francais',
      'arabic': 'العربية',
      'preferences': 'التفضيلات',
      'settingsSubtitle': 'خصص اللغة والمظهر والإشعارات.',
      'languageSettingSubtitle': 'اختر اللغة المستخدمة في جميع أنحاء التطبيق.',
      'themeSettingSubtitle': 'اختر وضع المظهر الأنسب لهذا الهاتف.',
      'logout': 'تسجيل الخروج',
      'save': 'حفظ',
      'loading': 'جاري التحميل...',
      'cancel': 'إلغاء',
      'retry': 'إعادة المحاولة',
      'refresh': 'تحديث',
      'open': 'فتح',
      'phone': 'الهاتف',
      'school': 'المؤسسة',
      'schoolId': 'معرف المؤسسة',
      'sessionUnavailable': 'الجلسة غير متاحة. يرجى تسجيل الدخول من جديد.',
      'profile': 'الملف الشخصي',
      'dashboard': 'لوحة التحكم',
      'agenda': 'الأجندة',
      'attendance': 'الحضور',
      'finance': 'المالية',
      'courses': 'الدروس',
      'welcomeBack': 'مرحبا بعودتك',
      'loginSubtitle': 'سجل الدخول بأمان للوصول إلى فضاء المدرسة والأجندة والتحديثات.',
      'emailAddress': 'البريد الإلكتروني',
      'emailHint': 'name@school.com',
      'password': 'كلمة المرور',
      'passwordHint': 'أدخل كلمة المرور',
      'changePassword': 'تغيير كلمة المرور',
      'changePasswordSubtitle': 'حدّث كلمة المرور لهذا الحساب بطريقة آمنة.',
      'currentPassword': 'كلمة المرور الحالية',
      'currentPasswordRequired': 'كلمة المرور الحالية مطلوبة.',
      'newPassword': 'كلمة المرور الجديدة',
      'newPasswordRequired': 'كلمة المرور الجديدة مطلوبة.',
      'newPasswordTooShort': 'استخدم 8 أحرف على الأقل.',
      'confirmPassword': 'تأكيد كلمة المرور',
      'confirmPasswordRequired': 'تأكيد كلمة المرور مطلوب.',
      'passwordConfirmationMismatch': 'كلمتا المرور غير متطابقتين.',
      'updatePassword': 'تحديث كلمة المرور',
      'passwordChangeSuccess': 'تم تحديث كلمة المرور بنجاح.',
      'passwordChangeError': 'تعذر تحديث كلمة المرور حاليا.',
      'signIn': 'تسجيل الدخول',
      'signInUnavailable': 'تعذر تسجيل الدخول حاليا. يرجى المحاولة مرة أخرى.',
      'emailRequired': 'البريد الإلكتروني مطلوب.',
      'emailInvalid': 'أدخل بريدا إلكترونيا صالحا.',
      'passwordRequired': 'كلمة المرور مطلوبة.',
      'loadingAgenda': 'جاري تحميل الأجندة',
      'loadingAgendaMessage': 'يتم جلب أحدث الأحداث من فضائك المدرسي.',
      'agendaUnavailable': 'تعذر تحميل الأجندة',
      'agendaEmptyTitle': 'لا توجد عناصر في الأجندة',
      'agendaListSubtitle': 'اسحب للتحديث ومزامنة أحداث المدرسة.',
      'openAgenda': 'فتح الأجندة',
      'latestAgendaUnavailable': 'تعذر تحميل آخر تحديثات الأجندة حاليا.',
      'nothingScheduledYet': 'لا توجد مواعيد بعد',
      'datePending': 'التاريخ قيد الانتظار',
      'atTimeSeparator': 'عند',
      'itemsCount': '{count} عناصر',
      'loadingNotifications': 'جاري تحميل الإشعارات',
      'loadingNotificationsMessage': 'جاري مزامنة آخر التنبيهات من فضائك المدرسي.',
      'notificationsUnavailable': 'تعذر تحميل الإشعارات',
      'notificationsEmptyTitle': 'لا توجد إشعارات',
      'notificationsEmptyMessage': 'ستظهر هنا التنبيهات الجديدة وتغييرات الأجندة وتحديثات المدرسة.',
      'unableToLoadNotificationsNow': 'تعذر تحميل الإشعارات حاليا.',
      'schoolInbox': 'صندوق المدرسة',
      'unreadNotificationsSummary': '{unread} تحديثات غير مقروءة من أصل {total} إشعارات حديثة.',
      'newLabel': 'جديد',
      'featurePreparing': 'ميزة {title} قيد الإعداد',
      'roleAccessReview': 'مراجعة الدور',
      'unsupportedMobileRole': 'هذا الدور غير مدعوم على الجوال',
      'unsupportedRoleMessage': 'تمت المصادقة على الدور "{role}" بنجاح، لكن لا توجد له بعد لوحة مخصصة على الجوال.',
      'noUserLoaded': 'لم يتم تحميل المستخدم.',
      'dashboardUnavailable': 'لوحة التحكم غير متاحة',
      'dashboardUnavailableMessage': 'لم يتم إرجاع بيانات مباشرة لهذا الحساب.',
      'unableToLoadDashboard': 'تعذر تحميل لوحة التحكم',
      'unableToLoadWorkspace': 'تعذر تحميل فضائك حاليا.',
      'liveOverview': 'نظرة مباشرة',
      'realtimeDataFallback': 'بيانات مباشرة من فضائك الموثق.',
      'childrenSection': 'الأبناء',
      'childrenSectionSubtitle': 'ملفات التلاميذ المرتبطة مع معلومات القسم والحضور.',
      'studentProfileSection': 'ملف التلميذ',
      'studentProfileSubtitle': 'القسم الحالي والحضور وملخص الأداء.',
      'recentNotifications': 'الإشعارات الأخيرة',
      'recentNotificationsSubtitle': 'آخر الرسائل من تدفق الإشعارات الحقيقي.',
      'openInbox': 'فتح الصندوق',
      'noRecentNotifications': 'لا توجد إشعارات حديثة لهذا الحساب.',
      'noGradesYet': 'لا توجد نقط بعد',
      'noAttendanceRecorded': 'لا توجد بيانات حضور',
      'classroomNotAssigned': 'لم يتم تعيين القسم بعد',
      'agendaComingNext': 'الأجندة لاحقا',
      'agendaComingNextMessage': 'هذا الدور لا يتوفر بعد على تدفق أجندة مخصص على الجوال. ما زال الفضاء الموثق والملف الشخصي والإشعارات متاحة.',
      'accountStatus': 'حالة الحساب',
      'accountStatusMessage': 'حسابك متصل بواجهة MyEdu الحقيقية. اللغة والمظهر والأجندة والإشعارات تستمر باستعمال نفس مسار المصادقة.',
      'familyOverviewFor': 'نظرة عائلية لـ {name}',
      'familyOverviewSubtitle': 'تابع أبناءك وتنبيهات المدرسة والإجراءات القادمة من فضاء مباشر واحد.',
      'readyForToday': 'جاهز لليوم، {name}',
      'studentOverviewSubtitle': 'ابق منظما مع جدولك وتنبيهاتك ووضعك الدراسي الحالي.',
      'welcomeBackName': 'مرحبا بعودتك، {name}',
      'defaultRoleSubtitle': 'استخدم بيانات المدرسة المباشرة والإشعارات الأخيرة وملفك الشخصي من فضاء موثق واحد.',
      'upcomingFamilyAgenda': 'أجندة العائلة القادمة',
      'upcomingAgenda': 'الأجندة القادمة',
      'parentAgendaTitle': 'أجندة ولي الأمر',
      'parentAgendaEmpty': 'لا توجد عناصر قادمة لأبنائك حاليا.',
      'studentAgendaTitle': 'أجندة التلميذ',
      'studentAgendaEmpty': 'لا توجد عناصر قادمة لقسمك حاليا.',
      'adminDashboard': 'لوحة الإدارة',
      'adminWorkspaceTitle': 'فضاء الإدارة المدرسية',
      'adminWorkspaceSubtitle': 'تابع المستخدمين والمالية وطلبات التحقق والإشارات التشغيلية من الواجهة الحقيقية.',
      'adminSpace': 'فضاء الإدارة',
      'globalAdmin': 'إدارة عامة',
      'directorDashboard': 'لوحة المدير',
      'directorWorkspaceTitle': 'نظرة قيادة المؤسسة',
      'directorWorkspaceSubtitle': 'تابع الحضور ونشاط الأقسام ومتابعة الأساتذة من لوحة مباشرة واحدة.',
      'directorSpace': 'فضاء الإدارة التربوية',
      'teacherDashboard': 'لوحة الأستاذ',
      'teacherWorkspaceTitle': 'فضاء الأستاذ',
      'teacherWorkspaceSubtitle': 'اطلع على الأقسام المسندة والحضور المعلق والجلسات الأخيرة والجدول الحقيقي.',
      'teacherSpace': 'فضاء الأستاذ',
      'schoolLifeDashboard': 'لوحة الحياة المدرسية',
      'schoolLifeWorkspaceTitle': 'عمليات الحياة المدرسية',
      'schoolLifeWorkspaceSubtitle': 'تابع حوادث الحضور وطلبات الخروج والمراقبة الأسبوعية الموجودة فعلا في المنصة.',
      'schoolLifeSpace': 'الحياة المدرسية',
      'parentDashboard': 'لوحة ولي الأمر',
      'newsTitle': 'أخبار المؤسسة',
      'newsQuickActionSubtitle': 'اطلع على آخر المستجدات والإعلانات المدرسية.',
      'newsLoadingMessage': 'جار تحميل أخبار المؤسسة.',
      'newsEmptyTitle': 'لا توجد أخبار حاليا',
      'newsEmptyMessage': 'ستظهر هنا الإعلانات المنشورة من المدرسة.',
      'newsLoadError': 'تعذر تحميل أخبار المؤسسة حاليا.',
      'newsPinnedLabel': 'مثبتة',
      'newsSchoolAudience': 'كل المؤسسة',
      'updateAvailableTitle': 'يوجد تحديث متاح',
      'updateAvailableMessage': 'هناك نسخة أحدث من التطبيق متاحة الآن.',
      'updateRequiredTitle': 'التحديث مطلوب',
      'updateRequiredMessage': 'يرجى تحديث التطبيق للمتابعة.',
      'updateNow': 'تحديث الآن',
      'updateLater': 'لاحقا',
      'updateLinkUnavailable': 'لا يوجد رابط تحديث مهيأ حاليا.',
      'transportTitle': 'النقل',
      'transportSubtitle': 'اطلع على المسار والجدول والحافلة وبيانات السائق.',
      'transportLoadingMessage': 'جار تحميل معلومات النقل.',
      'transportEmptyMessage': 'لا توجد أي خدمة نقل مفعلة حاليا.',
      'transportLoadError': 'تعذر تحميل معلومات النقل حاليا.',
      'transportActiveLabel': 'نشط',
      'transportInactiveLabel': 'غير نشط',
      'transportRouteLabel': 'المسار',
      'transportScheduleLabel': 'التوقيت',
      'transportVehicleLabel': 'الحافلة',
      'transportDriverLabel': 'السائق',
      'transportPickupPointLabel': 'نقطة الركوب',
      'documentsTitle': 'الوثائق',
      'documentsSubtitle': 'افتح الملفات المدرسية المشتركة مع دورك أو قسمك.',
      'documentsLoadingMessage': 'جار تحميل الوثائق المتاحة.',
      'documentsEmptyMessage': 'لا توجد وثائق مشتركة متاحة حاليا.',
      'documentsLoadError': 'تعذر تحميل الوثائق حاليا.',
      'behaviorNotesTitle': 'ملاحظات الحياة المدرسية',
      'behaviorNotesSubtitle': 'اطلع على الملاحظات والسجل السلوكي الظاهر للعائلة.',
      'behaviorNotesLoadingMessage': 'جار تحميل ملاحظات الحياة المدرسية.',
      'behaviorNotesEmptyMessage': 'لا توجد ملاحظات ظاهرة حاليا.',
      'behaviorNotesLoadError': 'تعذر تحميل ملاحظات الحياة المدرسية حاليا.',
      'parentSpace': 'فضاء ولي الأمر',
      'studentDashboard': 'لوحة التلميذ',
      'studentSpace': 'فضاء التلميذ',
      'appTitleWithRealtime': 'بيانات مباشرة من {school}.',
      'sectionItemFallback': 'عنصر',
      'schoolLifeOperations': 'عمليات الحياة المدرسية',
      'schoolLifeOperationsSubtitle': 'تابع عمليات المسح وطلبات الاستلام ومتابعة التلاميذ والملاحظات من شاشة واحدة.',
      'scanAttendance': 'مسح الحضور',
      'scanAttendanceSubtitle': 'أرسل رمز QR أو بطاقة بنفس قواعد المنصة على الويب.',
      'recentScans': 'عمليات المسح الأخيرة',
      'recentScansSubtitle': 'آخر عمليات تسجيل الحضور اليوم.',
      'pickupRequestsTitle': 'طلبات الاستلام',
      'pickupRequestsSubtitle': 'راجع الطلبات المعلقة والموافق عليها.',
      'behaviorFollowUpTitle': 'متابعة السلوك',
      'behaviorFollowUpSubtitle': 'آخر الملاحظات السلوكية والانضباطية.',
      'studentsFollowUpTitle': 'تلاميذ يحتاجون متابعة',
      'studentsFollowUpSubtitle': 'التلاميذ الذين يحتاجون مراقبة أو متابعة أقرب حاليا.',
      'approve': 'موافقة',
      'reject': 'رفض',
      'complete': 'إكمال',
      'scanCodeLabel': 'رمز التلميذ',
      'scanCodeHint': 'أدخل رمز QR أو البطاقة',
      'scanSubmit': 'إرسال المسح',
      'scanLatestResult': 'آخر نتيجة مسح',
      'scanSuccess': 'تم تسجيل المسح بنجاح.',
      'scanFailed': 'فشل المسح.',
      'scanCameraTitle': 'المسح بالكاميرا مباشرة',
      'scanCameraInstruction': 'ضع رمز QR أو رمز بطاقة التلميذ داخل الإطار. ثم يرسل التطبيق القيمة إلى نقطة الحضور الحالية في الخلفية.',
      'scanCameraReady': 'الكاميرا جاهزة للمسح',
      'scanCameraPaused': 'تم إيقاف الكاميرا مؤقتا',
      'scanCameraPermissionDenied': 'تم رفض إذن الكاميرا. ما زال بإمكانك إدخال الرمز يدويا في الأسفل.',
      'scanCameraUnavailable': 'المسح بالكاميرا غير متاح على هذا الجهاز حاليا. ما زال الإدخال اليدوي متاحا.',
      'scanSubmitting': 'جار إرسال عملية المسح إلى المنصة المدرسية...',
      'scanReadyMessage': 'استخدم الكاميرا أو حقل الإدخال اليدوي في الأسفل لإرسال عملية الحضور التالية.',
      'teacherTools': 'أدوات الأستاذ',
      'teacherToolsSubtitle': 'وصول سريع إلى مسح الحضور ومتابعة الأقسام.',
      'presentTodayLabel': 'حاضرون اليوم',
      'absentTodayLabel': 'غائبون اليوم',
      'lateTodayLabel': 'متأخرون اليوم',
      'pendingPickupsLabel': 'طلبات استلام معلقة',
      'absencesLabel': 'الغيابات',
      'behaviorLabel': 'السلوك',
      'gradesLabel': 'النقط',
      'checkInShort': 'دخول',
      'checkOutShort': 'خروج',
      'messages': 'الرسائل',
      'homeworkHistoryTitle': 'الواجبات',
      'homeworkHistorySubtitle': 'الواجبات الحديثة والمعلقة من منصة المدرسة.',
      'homeworkDetailTitle': 'تفاصيل الواجب',
      'homeworkEmptyTitle': 'لا توجد واجبات',
      'homeworkEmptyMessage': 'ستظهر هنا الواجبات المنشورة من مدرستك.',
      'homeworkUnableToLoad': 'تعذر تحميل الواجبات حاليا.',
      'homeworkDueDate': 'موعد التسليم',
      'homeworkTeacher': 'الأستاذ',
      'homeworkClassroom': 'القسم',
      'homeworkSubject': 'المادة',
      'homeworkInstructions': 'التعليمات',
      'homeworkAttachments': 'المرفقات',
      'homeworkAffectedChildren': 'الأبناء المعنيون',
      'homeworkNoDescription': 'لا توجد تعليمات إضافية لهذا الواجب.',
      'homeworkAllFilter': 'الكل',
      'homeworkPendingFilter': 'قيد الانتظار',
      'homeworkRecentFilter': 'الأحدث',
      'loadingMessages': 'جاري تحميل الرسائل',
      'loadingMessagesMessage': 'جاري مزامنة آخر المحادثات من المنصة المدرسية.',
      'messagesEmptyTitle': 'لا توجد محادثات',
      'messagesEmptyMessage': 'ستظهر محادثاتك المدرسية هنا عند توفرها.',
      'messagesInboxSubtitle': 'آخر المحادثات المدرسية والردود غير المقروءة.',
      'messageReplyLabel': 'الرد',
      'messageReplyHint': 'اكتب ردك هنا',
      'messageSendReply': 'إرسال الرد',
      'messageReplyUnavailable': 'الرد غير متاح في هذه المحادثة.',
      'messageThreadUnavailable': 'تعذر تحميل هذه المحادثة حاليا.',
      'messageReplySent': 'تم إرسال الرد.',
      'messagePendingApproval': 'في انتظار مصادقة الإدارة قبل ظهوره للمستلم.',
      'messageComposeTitle': 'محادثة جديدة',
      'messageComposeSubtitle': 'ابدأ محادثة بنفس قواعد المستلمين المعتمدة في المنصة.',
      'messageComposeLoading': 'جار تحميل المستلمين المتاحين...',
      'messageComposeUnavailable': 'إنشاء المحادثة غير متاح',
      'messageComposeNoRecipients': 'لا يوجد مستلمون متاحون لهذا الحساب حاليا.',
      'messageComposeRoleUnavailable': 'يمكن لهذا الدور قراءة الرسائل على الهاتف، لكن بدء محادثة جديدة غير متاح هنا.',
      'messageComposeSubject': 'الموضوع',
      'messageComposeSubjectHint': 'ملخص قصير للرسالة',
      'messageComposeBody': 'الرسالة',
      'messageComposeBodyHint': 'اكتب رسالتك هنا',
      'messageComposeSend': 'إرسال الرسالة',
      'messageComposeSent': 'تم بدء المحادثة.',
      'messageComposeBodyValidation': 'الرجاء إدخال 5 أحرف على الأقل.',
      'messageComposeRecipientValidation': 'الرجاء اختيار مستلم واحد على الأقل.',
      'messageComposeClassrooms': 'الأقسام',
      'messageComposeClassroomsSubtitle': 'أرسل رسالة واحدة إلى قسم كامل.',
      'messageComposeParents': 'الآباء',
      'messageComposeParentsSubtitle': 'اختر ولي أمر واحدا أو أكثر.',
      'messageComposeStaff': 'الطاقم',
      'messageComposeStaffSubtitle': 'المدرسون والإدارة المسموح بهم من المنصة.',
      'messageComposeRecipients': 'المستلمون',
      'messageComposeRecipientsSubtitle': 'اختر جهة اتصال مدرسية معتمدة.',
      'quickActions': 'إجراءات سريعة',
      'todayFocus': 'تركيز اليوم',
      'recentActivity': 'النشاط الأخير',
      'messagesFilterAll': 'الكل',
      'messagesFilterUnread': 'غير المقروءة',
      'messagesFilterMessages': 'الرسائل',
      'messagesFilterSchool': 'المدرسة',
      'markRead': 'تحديد كمقروء',
      'permissionCenterTitle': 'أكمل إعداد التطبيق',
      'permissionCenterSubtitle': 'فعّل الأذونات التي تجعل MyEdu أكثر فائدة على هذا الهاتف.',
      'permissionNotificationTitle': 'ابق على اطلاع دائم',
      'permissionNotificationSubtitle': 'اسمح بالإشعارات لرسائل المدرسة والتنبيهات وتغييرات الجدول والموافقات.',
      'permissionCameraTitle': 'المسح أسرع مع إذن الكاميرا',
      'permissionCameraSubtitle': 'يتيح إذن الكاميرا مسح رموز QR والبطاقات في عمليات الحضور.',
      'permissionOpenSettings': 'فتح الإعدادات',
      'permissionMaybeLater': 'لاحقا',
      'permissionContinue': 'متابعة',
      'permissionActivate': 'تفعيل',
      'permissionEnabledStatus': 'مفعّل',
      'permissionNeedsAttentionStatus': 'يحتاج متابعة',
      'permissionDeniedStatus': 'تم رفض الإذن',
      'permissionPermanentlyDeniedStatus': 'فعّل من الإعدادات',
      'permissionNotificationsReady': 'الإشعارات مفعلة على هذا الهاتف.',
      'permissionNotificationsDeniedHelp': 'يمكنك إعادة المحاولة الآن أو المتابعة وتفعيلها لاحقا من الإعدادات.',
      'permissionNotificationsPermanentlyDeniedHelp': 'أندرويد يمنع هذا الإذن حاليا. افتح إعدادات النظام لتفعيل الإشعارات.',
      'permissionCameraReady': 'إذن الكاميرا مفعّل لعمليات المسح الآمنة.',
      'permissionCameraDeniedHelp': 'يمكنك إعادة المحاولة الآن. وسيبقى الإدخال اليدوي متاحا في شاشة المسح.',
      'permissionCameraPermanentlyDeniedHelp': 'أندرويد يمنع إذن الكاميرا حاليا. افتح الإعدادات إذا أردت تفعيل المسح.',
      'cameraReadyHelp': 'أصبح إذن الكاميرا جاهزا لعمليات مسح الحضور الآمنة.',
    },
  };

  String _text(String key) =>
      _localizedValues[locale.languageCode]?[key] ?? _localizedValues['fr']![key]!;

  String _format(String key, Map<String, String> values) {
    var result = _text(key);
    values.forEach((String placeholder, String value) {
      result = result.replaceAll('{$placeholder}', value);
    });
    return result;
  }

  String get appTitle => _text('appTitle');
  String get brandTagline => _text('brandTagline');
  String get settings => _text('settings');
  String get language => _text('language');
  String get theme => _text('theme');
  String get notifications => _text('notifications');
  String get notificationsEnabled => _text('notificationsEnabled');
  String get notificationsDescription => _text('notificationsDescription');
  String get testNotification => _text('testNotification');
  String get notificationSent => _text('notificationSent');
  String get notificationPermissionGranted => _text('notificationPermissionGranted');
  String get notificationPermissionDenied => _text('notificationPermissionDenied');
  String get notificationDisabled => _text('notificationDisabled');
  String get notificationPermissionPrompt => _text('notificationPermissionPrompt');
  String get remotePushStatus => _text('remotePushStatus');
  String get protectedByAuth => _text('protectedByAuth');
  String get light => _text('light');
  String get dark => _text('dark');
  String get system => _text('system');
  String get english => _text('english');
  String get french => _text('french');
  String get arabic => _text('arabic');
  String get preferences => _text('preferences');
  String get settingsSubtitle => _text('settingsSubtitle');
  String get languageSettingSubtitle => _text('languageSettingSubtitle');
  String get themeSettingSubtitle => _text('themeSettingSubtitle');
  String get logout => _text('logout');
  String get save => _text('save');
  String get loading => _text('loading');
  String get cancel => _text('cancel');
  String get retry => _text('retry');
  String get refresh => _text('refresh');
  String get open => _text('open');
  String get phone => _text('phone');
  String get school => _text('school');
  String get schoolId => _text('schoolId');
  String get sessionUnavailable => _text('sessionUnavailable');
  String get profile => _text('profile');
  String get dashboard => _text('dashboard');
  String get agenda => _text('agenda');
  String get attendance => _text('attendance');
  String get finance => _text('finance');
  String get courses => _text('courses');
  String get welcomeBack => _text('welcomeBack');
  String get loginSubtitle => _text('loginSubtitle');
  String get emailAddress => _text('emailAddress');
  String get emailHint => _text('emailHint');
  String get password => _text('password');
  String get passwordHint => _text('passwordHint');
  String get changePassword => _text('changePassword');
  String get changePasswordSubtitle => _text('changePasswordSubtitle');
  String get currentPassword => _text('currentPassword');
  String get currentPasswordRequired => _text('currentPasswordRequired');
  String get newPassword => _text('newPassword');
  String get newPasswordRequired => _text('newPasswordRequired');
  String get newPasswordTooShort => _text('newPasswordTooShort');
  String get confirmPassword => _text('confirmPassword');
  String get confirmPasswordRequired => _text('confirmPasswordRequired');
  String get passwordConfirmationMismatch => _text('passwordConfirmationMismatch');
  String get updatePassword => _text('updatePassword');
  String get passwordChangeSuccess => _text('passwordChangeSuccess');
  String get passwordChangeError => _text('passwordChangeError');
  String get signIn => _text('signIn');
  String get signInUnavailable => _text('signInUnavailable');
  String get emailRequired => _text('emailRequired');
  String get emailInvalid => _text('emailInvalid');
  String get passwordRequired => _text('passwordRequired');
  String get loadingAgenda => _text('loadingAgenda');
  String get loadingAgendaMessage => _text('loadingAgendaMessage');
  String get agendaUnavailable => _text('agendaUnavailable');
  String get agendaEmptyTitle => _text('agendaEmptyTitle');
  String get agendaListSubtitle => _text('agendaListSubtitle');
  String get openAgenda => _text('openAgenda');
  String get latestAgendaUnavailable => _text('latestAgendaUnavailable');
  String get nothingScheduledYet => _text('nothingScheduledYet');
  String get datePending => _text('datePending');
  String get atTimeSeparator => _text('atTimeSeparator');
  String get loadingNotifications => _text('loadingNotifications');
  String get loadingNotificationsMessage => _text('loadingNotificationsMessage');
  String get notificationsUnavailable => _text('notificationsUnavailable');
  String get notificationsEmptyTitle => _text('notificationsEmptyTitle');
  String get notificationsEmptyMessage => _text('notificationsEmptyMessage');
  String get unableToLoadNotificationsNow => _text('unableToLoadNotificationsNow');
  String get schoolInbox => _text('schoolInbox');
  String get newLabel => _text('newLabel');
  String get roleAccessReview => _text('roleAccessReview');
  String get unsupportedMobileRole => _text('unsupportedMobileRole');
  String get noUserLoaded => _text('noUserLoaded');
  String get dashboardUnavailable => _text('dashboardUnavailable');
  String get dashboardUnavailableMessage => _text('dashboardUnavailableMessage');
  String get unableToLoadDashboard => _text('unableToLoadDashboard');
  String get unableToLoadWorkspace => _text('unableToLoadWorkspace');
  String get liveOverview => _text('liveOverview');
  String get realtimeDataFallback => _text('realtimeDataFallback');
  String get childrenSection => _text('childrenSection');
  String get childrenSectionSubtitle => _text('childrenSectionSubtitle');
  String get studentProfileSection => _text('studentProfileSection');
  String get studentProfileSubtitle => _text('studentProfileSubtitle');
  String get recentNotifications => _text('recentNotifications');
  String get recentNotificationsSubtitle => _text('recentNotificationsSubtitle');
  String get openInbox => _text('openInbox');
  String get noRecentNotifications => _text('noRecentNotifications');
  String get noGradesYet => _text('noGradesYet');
  String get noAttendanceRecorded => _text('noAttendanceRecorded');
  String get classroomNotAssigned => _text('classroomNotAssigned');
  String get agendaComingNext => _text('agendaComingNext');
  String get agendaComingNextMessage => _text('agendaComingNextMessage');
  String get accountStatus => _text('accountStatus');
  String get accountStatusMessage => _text('accountStatusMessage');
  String get familyOverviewSubtitle => _text('familyOverviewSubtitle');
  String get studentOverviewSubtitle => _text('studentOverviewSubtitle');
  String get defaultRoleSubtitle => _text('defaultRoleSubtitle');
  String get upcomingFamilyAgenda => _text('upcomingFamilyAgenda');
  String get upcomingAgenda => _text('upcomingAgenda');
  String get parentAgendaTitle => _text('parentAgendaTitle');
  String get parentAgendaEmpty => _text('parentAgendaEmpty');
  String get studentAgendaTitle => _text('studentAgendaTitle');
  String get studentAgendaEmpty => _text('studentAgendaEmpty');
  String get adminDashboard => _text('adminDashboard');
  String get adminWorkspaceTitle => _text('adminWorkspaceTitle');
  String get adminWorkspaceSubtitle => _text('adminWorkspaceSubtitle');
  String get adminSpace => _text('adminSpace');
  String get globalAdmin => _text('globalAdmin');
  String get directorDashboard => _text('directorDashboard');
  String get directorWorkspaceTitle => _text('directorWorkspaceTitle');
  String get directorWorkspaceSubtitle => _text('directorWorkspaceSubtitle');
  String get directorSpace => _text('directorSpace');
  String get teacherDashboard => _text('teacherDashboard');
  String get teacherWorkspaceTitle => _text('teacherWorkspaceTitle');
  String get teacherWorkspaceSubtitle => _text('teacherWorkspaceSubtitle');
  String get teacherSpace => _text('teacherSpace');
  String get schoolLifeDashboard => _text('schoolLifeDashboard');
  String get schoolLifeWorkspaceTitle => _text('schoolLifeWorkspaceTitle');
  String get schoolLifeWorkspaceSubtitle => _text('schoolLifeWorkspaceSubtitle');
  String get schoolLifeSpace => _text('schoolLifeSpace');
  String get parentDashboard => _text('parentDashboard');
  String get parentAppointmentsTitle => _text('parentAppointmentsTitle');
  String get parentAppointmentsSubtitle => _text('parentAppointmentsSubtitle');
  String get appointmentTopicLabel => _text('appointmentTopicLabel');
  String get appointmentPreferredDateLabel => _text('appointmentPreferredDateLabel');
  String get appointmentPickDateHint => _text('appointmentPickDateHint');
  String get appointmentChildLabel => _text('appointmentChildLabel');
  String get appointmentNoSpecificChild => _text('appointmentNoSpecificChild');
  String get appointmentPhoneLabel => _text('appointmentPhoneLabel');
  String get appointmentDetailsLabel => _text('appointmentDetailsLabel');
  String get appointmentRequestAction => _text('appointmentRequestAction');
  String get appointmentRequestSuccess => _text('appointmentRequestSuccess');
  String get appointmentHistoryTitle => _text('appointmentHistoryTitle');
  String get appointmentNoHistory => _text('appointmentNoHistory');
  String get appointmentLoadError => _text('appointmentLoadError');
  String get appointmentSubmitError => _text('appointmentSubmitError');
  String get appointmentValidationMessage => _text('appointmentValidationMessage');
  String get newsTitle => _text('newsTitle');
  String get newsQuickActionSubtitle => _text('newsQuickActionSubtitle');
  String get newsLoadingMessage => _text('newsLoadingMessage');
  String get newsEmptyTitle => _text('newsEmptyTitle');
  String get newsEmptyMessage => _text('newsEmptyMessage');
  String get newsLoadError => _text('newsLoadError');
  String get newsPinnedLabel => _text('newsPinnedLabel');
  String get newsSchoolAudience => _text('newsSchoolAudience');
  String get updateAvailableTitle => _text('updateAvailableTitle');
  String get updateAvailableMessage => _text('updateAvailableMessage');
  String get updateRequiredTitle => _text('updateRequiredTitle');
  String get updateRequiredMessage => _text('updateRequiredMessage');
  String get updateNow => _text('updateNow');
  String get updateLater => _text('updateLater');
  String get updateLinkUnavailable => _text('updateLinkUnavailable');
  String get transportTitle => _text('transportTitle');
  String get transportSubtitle => _text('transportSubtitle');
  String get transportLoadingMessage => _text('transportLoadingMessage');
  String get transportEmptyMessage => _text('transportEmptyMessage');
  String get transportLoadError => _text('transportLoadError');
  String get transportActiveLabel => _text('transportActiveLabel');
  String get transportInactiveLabel => _text('transportInactiveLabel');
  String get transportRouteLabel => _text('transportRouteLabel');
  String get transportScheduleLabel => _text('transportScheduleLabel');
  String get transportVehicleLabel => _text('transportVehicleLabel');
  String get transportDriverLabel => _text('transportDriverLabel');
  String get transportPickupPointLabel => _text('transportPickupPointLabel');
  String get documentsTitle => _text('documentsTitle');
  String get documentsSubtitle => _text('documentsSubtitle');
  String get documentsLoadingMessage => _text('documentsLoadingMessage');
  String get documentsEmptyMessage => _text('documentsEmptyMessage');
  String get documentsLoadError => _text('documentsLoadError');
  String get behaviorNotesTitle => _text('behaviorNotesTitle');
  String get behaviorNotesSubtitle => _text('behaviorNotesSubtitle');
  String get behaviorNotesLoadingMessage => _text('behaviorNotesLoadingMessage');
  String get behaviorNotesEmptyMessage => _text('behaviorNotesEmptyMessage');
  String get behaviorNotesLoadError => _text('behaviorNotesLoadError');
  String get parentSpace => _text('parentSpace');
  String get studentDashboard => _text('studentDashboard');
  String get studentSpace => _text('studentSpace');
  String get sectionItemFallback => _text('sectionItemFallback');
  String get schoolLifeOperations => _text('schoolLifeOperations');
  String get schoolLifeOperationsSubtitle => _text('schoolLifeOperationsSubtitle');
  String get scanAttendance => _text('scanAttendance');
  String get scanAttendanceSubtitle => _text('scanAttendanceSubtitle');
  String get recentScans => _text('recentScans');
  String get recentScansSubtitle => _text('recentScansSubtitle');
  String get pickupRequestsTitle => _text('pickupRequestsTitle');
  String get pickupRequestsSubtitle => _text('pickupRequestsSubtitle');
  String get behaviorFollowUpTitle => _text('behaviorFollowUpTitle');
  String get behaviorFollowUpSubtitle => _text('behaviorFollowUpSubtitle');
  String get studentsFollowUpTitle => _text('studentsFollowUpTitle');
  String get studentsFollowUpSubtitle => _text('studentsFollowUpSubtitle');
  String get approve => _text('approve');
  String get reject => _text('reject');
  String get complete => _text('complete');
  String get scanCodeLabel => _text('scanCodeLabel');
  String get scanCodeHint => _text('scanCodeHint');
  String get scanSubmit => _text('scanSubmit');
  String get scanLatestResult => _text('scanLatestResult');
  String get scanSuccess => _text('scanSuccess');
  String get scanFailed => _text('scanFailed');
  String get scanCameraTitle => _text('scanCameraTitle');
  String get scanCameraInstruction => _text('scanCameraInstruction');
  String get scanCameraReady => _text('scanCameraReady');
  String get scanCameraPaused => _text('scanCameraPaused');
  String get scanCameraPermissionDenied => _text('scanCameraPermissionDenied');
  String get scanCameraUnavailable => _text('scanCameraUnavailable');
  String get scanSubmitting => _text('scanSubmitting');
  String get scanReadyMessage => _text('scanReadyMessage');
  String get teacherTools => _text('teacherTools');
  String get teacherToolsSubtitle => _text('teacherToolsSubtitle');
  String get presentTodayLabel => _text('presentTodayLabel');
  String get absentTodayLabel => _text('absentTodayLabel');
  String get lateTodayLabel => _text('lateTodayLabel');
  String get pendingPickupsLabel => _text('pendingPickupsLabel');
  String get absencesLabel => _text('absencesLabel');
  String get behaviorLabel => _text('behaviorLabel');
  String get gradesLabel => _text('gradesLabel');
  String get checkInShort => _text('checkInShort');
  String get checkOutShort => _text('checkOutShort');
  String get messages => _text('messages');
  String get homeworkHistoryTitle => _text('homeworkHistoryTitle');
  String get homeworkHistorySubtitle => _text('homeworkHistorySubtitle');
  String get homeworkDetailTitle => _text('homeworkDetailTitle');
  String get homeworkEmptyTitle => _text('homeworkEmptyTitle');
  String get homeworkEmptyMessage => _text('homeworkEmptyMessage');
  String get homeworkUnableToLoad => _text('homeworkUnableToLoad');
  String get homeworkUnavailableMessage => _text('homeworkUnavailableMessage');
  String get homeworkDueDate => _text('homeworkDueDate');
  String get homeworkTeacher => _text('homeworkTeacher');
  String get homeworkClassroom => _text('homeworkClassroom');
  String get homeworkSubject => _text('homeworkSubject');
  String get homeworkInstructions => _text('homeworkInstructions');
  String get homeworkAttachments => _text('homeworkAttachments');
  String get homeworkAffectedChildren => _text('homeworkAffectedChildren');
  String get homeworkNoDescription => _text('homeworkNoDescription');
  String get homeworkAllFilter => _text('homeworkAllFilter');
  String get homeworkPendingFilter => _text('homeworkPendingFilter');
  String get homeworkRecentFilter => _text('homeworkRecentFilter');
  String get loadingMessages => _text('loadingMessages');
  String get loadingMessagesMessage => _text('loadingMessagesMessage');
  String get messagesEmptyTitle => _text('messagesEmptyTitle');
  String get messagesEmptyMessage => _text('messagesEmptyMessage');
  String get messagesInboxSubtitle => _text('messagesInboxSubtitle');
  String get messageReplyLabel => _text('messageReplyLabel');
  String get messageReplyHint => _text('messageReplyHint');
  String get messageSendReply => _text('messageSendReply');
  String get messageReplyUnavailable => _text('messageReplyUnavailable');
  String get messageThreadUnavailable => _text('messageThreadUnavailable');
  String get messageReplySent => _text('messageReplySent');
  String get messagePendingApproval => _text('messagePendingApproval');
  String get messageComposeTitle => _text('messageComposeTitle');
  String get messageComposeSubtitle => _text('messageComposeSubtitle');
  String get messageComposeLoading => _text('messageComposeLoading');
  String get messageComposeUnavailable => _text('messageComposeUnavailable');
  String get messageComposeNoRecipients => _text('messageComposeNoRecipients');
  String get messageComposeRoleUnavailable => _text('messageComposeRoleUnavailable');
  String get messageComposeSubject => _text('messageComposeSubject');
  String get messageComposeSubjectHint => _text('messageComposeSubjectHint');
  String get messageComposeBody => _text('messageComposeBody');
  String get messageComposeBodyHint => _text('messageComposeBodyHint');
  String get messageComposeSend => _text('messageComposeSend');
  String get messageComposeSent => _text('messageComposeSent');
  String get messageComposeBodyValidation => _text('messageComposeBodyValidation');
  String get messageComposeRecipientValidation => _text('messageComposeRecipientValidation');
  String get messageComposeClassrooms => _text('messageComposeClassrooms');
  String get messageComposeClassroomsSubtitle => _text('messageComposeClassroomsSubtitle');
  String get messageComposeParents => _text('messageComposeParents');
  String get messageComposeParentsSubtitle => _text('messageComposeParentsSubtitle');
  String get messageComposeStaff => _text('messageComposeStaff');
  String get messageComposeStaffSubtitle => _text('messageComposeStaffSubtitle');
  String get messageComposeRecipients => _text('messageComposeRecipients');
  String get messageComposeRecipientsSubtitle => _text('messageComposeRecipientsSubtitle');
  String get quickActions => _text('quickActions');
  String get todayFocus => _text('todayFocus');
  String get recentActivity => _text('recentActivity');
  String get messagesFilterAll => _text('messagesFilterAll');
  String get messagesFilterUnread => _text('messagesFilterUnread');
  String get messagesFilterMessages => _text('messagesFilterMessages');
  String get messagesFilterSchool => _text('messagesFilterSchool');
  String get markRead => _text('markRead');
  String get permissionCenterTitle => _text('permissionCenterTitle');
  String get permissionCenterSubtitle => _text('permissionCenterSubtitle');
  String get permissionNotificationTitle => _text('permissionNotificationTitle');
  String get permissionNotificationSubtitle => _text('permissionNotificationSubtitle');
  String get permissionCameraTitle => _text('permissionCameraTitle');
  String get permissionCameraSubtitle => _text('permissionCameraSubtitle');
  String get permissionOpenSettings => _text('permissionOpenSettings');
  String get permissionMaybeLater => _text('permissionMaybeLater');
  String get permissionContinue => _text('permissionContinue');
  String get permissionActivate => _text('permissionActivate');
  String get permissionEnabledStatus => _text('permissionEnabledStatus');
  String get permissionNeedsAttentionStatus => _text('permissionNeedsAttentionStatus');
  String get permissionDeniedStatus => _text('permissionDeniedStatus');
  String get permissionPermanentlyDeniedStatus => _text('permissionPermanentlyDeniedStatus');
  String get permissionNotificationsReady => _text('permissionNotificationsReady');
  String get permissionNotificationsDeniedHelp => _text('permissionNotificationsDeniedHelp');
  String get permissionNotificationsPermanentlyDeniedHelp => _text('permissionNotificationsPermanentlyDeniedHelp');
  String get permissionCameraReady => _text('permissionCameraReady');
  String get permissionCameraDeniedHelp => _text('permissionCameraDeniedHelp');
  String get permissionCameraPermanentlyDeniedHelp => _text('permissionCameraPermanentlyDeniedHelp');
  String get cameraReadyHelp => _text('cameraReadyHelp');

  String languageLabel(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return arabic;
      case 'en':
        return english;
      case 'fr':
      default:
        return french;
    }
  }

  String themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return light;
      case ThemeMode.dark:
        return dark;
      case ThemeMode.system:
        return system;
    }
  }

  String itemsCount(int count) => _format('itemsCount', <String, String>{'count': '$count'});
  String unreadNotificationsSummary(int unread, int total) => _format(
        'unreadNotificationsSummary',
        <String, String>{'unread': '$unread', 'total': '$total'},
      );
  String featurePreparing(String title) => _format('featurePreparing', <String, String>{'title': title});
  String unsupportedRoleMessage(String role) =>
      _format('unsupportedRoleMessage', <String, String>{'role': role});
  String familyOverviewFor(String name) =>
      _format('familyOverviewFor', <String, String>{'name': name});
  String readyForToday(String name) =>
      _format('readyForToday', <String, String>{'name': name});
  String welcomeBackName(String name) =>
      _format('welcomeBackName', <String, String>{'name': name});
  String realtimeDataFrom(String school) =>
      _format('appTitleWithRealtime', <String, String>{'school': school});

  String appointmentStatusLabel(String status) {
    return switch (status) {
      'approved' => switch (locale.languageCode) {
          'ar' => 'مقبول',
          'en' => 'Approved',
          _ => 'Approuve',
        },
      'completed' => switch (locale.languageCode) {
          'ar' => 'منتهي',
          'en' => 'Completed',
          _ => 'Termine',
        },
      'rejected' => switch (locale.languageCode) {
          'ar' => 'مرفوض',
          'en' => 'Rejected',
          _ => 'Refuse',
        },
      _ => switch (locale.languageCode) {
          'ar' => 'قيد الانتظار',
          'en' => 'Pending',
          _ => 'En attente',
        },
    };
  }

  String roleLabel(String role) {
    switch (role.trim().toLowerCase()) {
      case 'super_admin':
        return switch (locale.languageCode) {
          'ar' => 'المشرف العام',
          'fr' => 'Super administrateur',
          _ => 'Super Admin',
        };
      case 'admin':
        return switch (locale.languageCode) {
          'ar' => 'الادارة',
          'fr' => 'Administration',
          _ => 'Admin',
        };
      case 'director':
        return switch (locale.languageCode) {
          'ar' => 'المدير',
          'fr' => 'Directeur',
          _ => 'Director',
        };
      case 'teacher':
        return switch (locale.languageCode) {
          'ar' => 'الاستاذ',
          'fr' => 'Enseignant',
          _ => 'Teacher',
        };
      case 'school_life':
        return switch (locale.languageCode) {
          'ar' => 'الحياة المدرسية',
          'fr' => 'Vie scolaire',
          _ => 'School Life',
        };
      case 'parent':
        return switch (locale.languageCode) {
          'ar' => 'ولي الامر',
          'fr' => 'Parent',
          _ => 'Parent',
        };
      case 'student':
        return switch (locale.languageCode) {
          'ar' => 'التلميذ',
          'fr' => 'Eleve',
          _ => 'Student',
        };
      default:
        return role;
    }
  }

  String roleInsightsTitle(String role) {
    switch (role.trim().toLowerCase()) {
      case 'parent':
        return switch (locale.languageCode) {
          'ar' => 'تفاصيل العائلة',
          'fr' => 'Details famille',
          _ => 'Family details',
        };
      case 'student':
        return switch (locale.languageCode) {
          'ar' => 'المتابعة الدراسية',
          'fr' => 'Suivi scolaire',
          _ => 'Academic details',
        };
      case 'teacher':
        return switch (locale.languageCode) {
          'ar' => 'تفاصيل الاقسام',
          'fr' => 'Details des classes',
          _ => 'Class details',
        };
      case 'director':
        return switch (locale.languageCode) {
          'ar' => 'متابعة الادارة',
          'fr' => 'Suivi direction',
          _ => 'Leadership details',
        };
      case 'admin':
        return switch (locale.languageCode) {
          'ar' => 'مركز العمليات',
          'fr' => 'Hub operations',
          _ => 'Operations hub',
        };
      case 'super_admin':
        return switch (locale.languageCode) {
          'ar' => 'نظرة عامة عالمية',
          'fr' => 'Vue globale',
          _ => 'Global overview',
        };
      default:
        return dashboard;
    }
  }

  String roleInsightsSubtitle(String role) {
    switch (role.trim().toLowerCase()) {
      case 'parent':
        return switch (locale.languageCode) {
          'ar' => 'حضور ونتائج ورسوم ابنائك من البيانات الحقيقية.',
          'fr' => 'Presences, resultats et finance de vos enfants a partir des donnees reelles.',
          _ => 'Attendance, grades, and finance details for your children from live data.',
        };
      case 'student':
        return switch (locale.languageCode) {
          'ar' => 'النتائج والحضور والواجبات من المنصة الحقيقية.',
          'fr' => 'Resultats, presence et devoirs issus de la plateforme reelle.',
          _ => 'Results, attendance, and homework from the real platform.',
        };
      case 'teacher':
        return switch (locale.languageCode) {
          'ar' => 'الاقسام المكلف بها والحصص وسير المتابعة اليومية.',
          'fr' => 'Classes attribuees, emploi du temps et suivi quotidien.',
          _ => 'Assigned classes, timetable, and recent teaching follow-up.',
        };
      case 'director':
        return switch (locale.languageCode) {
          'ar' => 'تنبيهات الحضور ومتابعة الاقسام والاساتذة.',
          'fr' => 'Alertes de presence et suivi des classes et enseignants.',
          _ => 'Attendance alerts and classroom or teacher follow-up.',
        };
      case 'admin':
        return switch (locale.languageCode) {
          'ar' => 'المستخدمون والاقسام والمالية من نفس البيانات المعتمدة.',
          'fr' => 'Utilisateurs, classes et finance depuis les donnees de production.',
          _ => 'Users, classrooms, and finance insights from the production backend.',
        };
      case 'super_admin':
        return switch (locale.languageCode) {
          'ar' => 'مؤشرات عامة وصحة المؤسسات على مستوى المنصة.',
          'fr' => 'Indicateurs globaux et sante des etablissements.',
          _ => 'Global KPIs and school health across the platform.',
        };
      default:
        return realtimeDataFallback;
    }
  }

  String dashboardSectionTitle(String key, String fallback) {
    switch (key) {
      case 'recent_results':
        return switch (locale.languageCode) {
          'ar' => 'اخر النتائج',
          'fr' => 'Resultats recents',
          _ => 'Recent results',
        };
      case 'attendance_history':
        return switch (locale.languageCode) {
          'ar' => 'سجل الحضور',
          'fr' => 'Historique de presence',
          _ => 'Attendance history',
        };
      case 'finance':
        return switch (locale.languageCode) {
          'ar' => 'الوضعية المالية',
          'fr' => 'Situation financiere',
          _ => 'Finance status',
        };
      case 'subject_averages':
        return switch (locale.languageCode) {
          'ar' => 'معدلات المواد',
          'fr' => 'Moyennes par matiere',
          _ => 'Subject averages',
        };
      case 'upcoming_homeworks':
        return switch (locale.languageCode) {
          'ar' => 'الواجبات القادمة',
          'fr' => 'Devoirs a venir',
          _ => 'Upcoming homework',
        };
      case 'assigned_classes':
        return switch (locale.languageCode) {
          'ar' => 'الاقسام المكلف بها',
          'fr' => 'Classes attribuees',
          _ => 'Assigned classes',
        };
      case 'attendance_pending':
        return switch (locale.languageCode) {
          'ar' => 'الحضور المطلوب',
          'fr' => 'Presence a completer',
          _ => 'Attendance to complete',
        };
      case 'recent_sessions':
        return switch (locale.languageCode) {
          'ar' => 'اخر الحصص',
          'fr' => 'Sessions recentes',
          _ => 'Recent sessions',
        };
      case 'timetable':
        return switch (locale.languageCode) {
          'ar' => 'معاينة استعمال الزمن',
          'fr' => 'Apercu emploi du temps',
          _ => 'Timetable preview',
        };
      case 'weekly_attendance':
        return switch (locale.languageCode) {
          'ar' => 'نظرة اسبوعية للحضور',
          'fr' => 'Vue hebdomadaire de presence',
          _ => 'Weekly attendance overview',
        };
      case 'recent_attendance':
        return switch (locale.languageCode) {
          'ar' => 'اخر حالات الحضور',
          'fr' => 'Incidents recents de presence',
          _ => 'Recent attendance incidents',
        };
      case 'pickup_requests':
        return pickupRequestsTitle;
      case 'behavior_follow_up':
        return behaviorFollowUpTitle;
      case 'student_follow_up':
        return studentsFollowUpTitle;
      case 'attendance':
        return switch (locale.languageCode) {
          'ar' => 'ملخص الحضور',
          'fr' => 'Vue presence',
          _ => 'Attendance overview',
        };
      case 'classrooms_no_courses':
        return switch (locale.languageCode) {
          'ar' => 'اقسام بلا دروس هذا الاسبوع',
          'fr' => 'Classes sans cours cette semaine',
          _ => 'Classes without courses this week',
        };
      case 'teachers_no_homeworks':
        return switch (locale.languageCode) {
          'ar' => 'اساتذة بلا واجبات هذا الاسبوع',
          'fr' => 'Enseignants sans devoirs cette semaine',
          _ => 'Teachers without homework this week',
        };
      case 'pending_homeworks':
        return switch (locale.languageCode) {
          'ar' => 'الواجبات في انتظار المراجعة',
          'fr' => 'Devoirs en attente de validation',
          _ => 'Pending homework approvals',
        };
      case 'recent_payments':
        return switch (locale.languageCode) {
          'ar' => 'اخر المدفوعات',
          'fr' => 'Paiements recents',
          _ => 'Recent payments',
        };
      case 'global_status':
        return switch (locale.languageCode) {
          'ar' => 'حالة المنصة',
          'fr' => 'Etat global de la plateforme',
          _ => 'Global platform status',
        };
      case 'schools':
        return switch (locale.languageCode) {
          'ar' => 'نظرة على المؤسسات',
          'fr' => 'Vue des etablissements',
          _ => 'Schools overview',
        };
      default:
        return backendText(fallback);
    }
  }

  String dashboardSectionSubtitle(String key, String fallback) {
    switch (key) {
      case 'recent_results':
        return switch (locale.languageCode) {
          'ar' => 'احدث النقط المسجلة في المنصة.',
          'fr' => 'Dernieres notes enregistrees dans la plateforme.',
          _ => 'Latest recorded grades from the platform.',
        };
      case 'attendance_history':
        return switch (locale.languageCode) {
          'ar' => 'اخر الغيابات والتاخرات المسجلة.',
          'fr' => 'Absences et retards recents.',
          _ => 'Recent absences and late arrivals.',
        };
      case 'finance':
        return switch (locale.languageCode) {
          'ar' => 'المبالغ المستحقة والاشهر غير المؤداة.',
          'fr' => 'Soldes dus et mois impayes.',
          _ => 'Outstanding balances and overdue months.',
        };
      case 'subject_averages':
        return switch (locale.languageCode) {
          'ar' => 'الاداء الحالي حسب كل مادة.',
          'fr' => 'Performance actuelle par matiere.',
          _ => 'Current academic performance grouped by subject.',
        };
      case 'upcoming_homeworks':
        return switch (locale.languageCode) {
          'ar' => 'الواجبات المبرمجة قريبا.',
          'fr' => 'Travaux a rendre prochainement.',
          _ => 'Due items already assigned in the platform.',
        };
      default:
        return backendText(fallback);
    }
  }

  String dashboardSectionEmpty(String key, String fallback) {
    switch (key) {
      case 'recent_results':
        return switch (locale.languageCode) {
          'ar' => 'لا توجد نتائج مسجلة حاليا.',
          'fr' => 'Aucun resultat disponible pour le moment.',
          _ => 'No grade records are available yet.',
        };
      case 'attendance_history':
        return switch (locale.languageCode) {
          'ar' => 'لا توجد بيانات حضور حديثة.',
          'fr' => 'Aucune donnee recente de presence.',
          _ => 'No recent attendance records were found.',
        };
      case 'finance':
        return switch (locale.languageCode) {
          'ar' => 'لا توجد وضعية مالية معلقة حاليا.',
          'fr' => 'Aucune situation financiere en attente actuellement.',
          _ => 'No outstanding finance records were found.',
        };
      default:
        return backendText(fallback);
    }
  }

  String backendText(String value) {
    if (value.isEmpty) {
      return value;
    }

    final normalized = value.trim();

    String translateExact(Map<String, String> entries) => entries[normalized] ?? normalized;

    switch (locale.languageCode) {
      case 'ar':
        if (normalized.startsWith('Unpaid months: ')) {
          return 'اشهر غير مؤداة: ${normalized.substring(15)}';
        }
        if (normalized.startsWith('Overdue: ')) {
          return 'متاخر: ${normalized.substring(9)}';
        }
        if (normalized.startsWith('Average across ') && normalized.endsWith(' results')) {
          final count = normalized.substring(15, normalized.length - 8);
          return 'معدل على $count نتائج';
        }
        if (normalized.startsWith('Absent: ') && normalized.contains(' | Late: ')) {
          return normalized.replaceFirst('Absent: ', 'غائب: ').replaceFirst(' | Late: ', ' | متاخر: ');
        }
        if (normalized.startsWith('Students: ')) {
          return 'التلاميذ: ${normalized.substring(10)}';
        }
        return translateExact(<String, String>{
          'Present': 'حاضر',
          'Absent': 'غائب',
          'Late': 'متاخر',
          'You': 'أنت',
          'Vous': 'أنت',
          'User': 'مستخدم',
          'Pending': 'قيد الانتظار',
          'Approved': 'مقبول',
          'Rejected': 'مرفوض',
          'Completed': 'مكتمل',
          'Active': 'نشط',
          'Inactive': 'غير نشط',
          'Attendance register pending for today': 'سجل الحضور ما زال غير مكتمل لليوم.',
          'Recorded at school': 'مسجل من المؤسسة',
          'students': 'تلميذا',
          'Alerts': 'تنبيهات',
          'Homework': 'واجب',
          'payment': 'اداء',
          'No course created this week': 'لم يتم انشاء درس هذا الاسبوع',
          'No homework published this week': 'لم يتم نشر واجبات هذا الاسبوع',
          'Linked student profiles': 'ملفات الابناء المرتبطة',
          'Attendance marked present': 'حضور مسجل',
          'Notifications waiting': 'اشعارات في الانتظار',
          'Outstanding balance': 'الرصيد المستحق',
          'Current classroom': 'القسم الحالي',
          'Last 30 days': 'اخر 30 يوما',
          'Recorded grades': 'النقط المسجلة',
          'Assigned groups': 'الاقسام المسندة',
          'Teaching load': 'الحمولة الدراسية',
          'Recorded this week': 'مسجل هذا الاسبوع',
          'Active records': 'سجلات نشطة',
          'Attendance monitoring': 'مراقبة الحضور',
          'Operations': 'العمليات',
          'Awaiting action': 'في انتظار المعالجة',
          'Total student records': 'اجمالي سجلات التلاميذ',
          'Faculty members': 'الاساتذة',
          'Learning groups': 'المجموعات الدراسية',
          'School attendance': 'حضور المؤسسة',
          'People in scope': 'المستخدمون ضمن المؤسسة',
          'Active student records': 'سجلات التلاميذ النشطة',
          'Attendance operations': 'عمليات الحضور',
          'Managed schools': 'المؤسسات المدارة',
          'Global student records': 'السجلات العامة للتلاميذ',
          'Global faculty count': 'اجمالي عدد الاساتذة',
          'Global payment volume': 'حجم الاداءات العام',
          'Pickup request approved.': 'تمت الموافقة على طلب الاستلام.',
          'Pickup request rejected.': 'تم رفض طلب الاستلام.',
          'Pickup request completed.': 'تم اكمال طلب الاستلام.',
          'Scan failed.': 'فشل تسجيل المسح.',
          'Scan recorded successfully.': 'تم تسجيل المسح بنجاح.',
          'En attente de validation admin avant affichage au destinataire.': 'في انتظار مصادقة الإدارة قبل ظهوره للمستلم.',
        });
      case 'fr':
        if (normalized.startsWith('Unpaid months: ')) {
          return 'Mois impayes : ${normalized.substring(15)}';
        }
        if (normalized.startsWith('Overdue: ')) {
          return 'En retard : ${normalized.substring(9)}';
        }
        if (normalized.startsWith('Average across ') && normalized.endsWith(' results')) {
          final count = normalized.substring(15, normalized.length - 8);
          return 'Moyenne sur $count resultats';
        }
        if (normalized.startsWith('Absent: ') && normalized.contains(' | Late: ')) {
          return normalized.replaceFirst('Absent: ', 'Absents : ').replaceFirst(' | Late: ', ' | Retards : ');
        }
        if (normalized.startsWith('Students: ')) {
          return 'Eleves : ${normalized.substring(10)}';
        }
        return translateExact(<String, String>{
          'Present': 'Present',
          'Absent': 'Absent',
          'Late': 'Retard',
          'You': 'Vous',
          'User': 'Utilisateur',
          'Pending': 'En attente',
          'Approved': 'Approuve',
          'Rejected': 'Rejete',
          'Completed': 'Termine',
          'Active': 'Actif',
          'Inactive': 'Inactif',
          'Attendance register pending for today': 'Le registre de presence du jour est encore en attente.',
          'Recorded at school': 'Enregistre a l ecole',
          'students': 'eleves',
          'Alerts': 'Alertes',
          'Homework': 'Devoir',
          'payment': 'paiement',
          'No course created this week': 'Aucun cours cree cette semaine',
          'No homework published this week': 'Aucun devoir publie cette semaine',
          'Linked student profiles': 'Profils eleves lies',
          'Attendance marked present': 'Presence marquee',
          'Notifications waiting': 'Notifications en attente',
          'Outstanding balance': 'Solde restant',
          'Current classroom': 'Classe actuelle',
          'Last 30 days': '30 derniers jours',
          'Recorded grades': 'Notes enregistrees',
          'Assigned groups': 'Classes attribuees',
          'Teaching load': 'Charge d enseignement',
          'Recorded this week': 'Enregistre cette semaine',
          'Active records': 'Dossiers actifs',
          'Attendance monitoring': 'Suivi de presence',
          'Operations': 'Operations',
          'Awaiting action': 'En attente d action',
          'Total student records': 'Total des eleves',
          'Faculty members': 'Enseignants',
          'Learning groups': 'Groupes d apprentissage',
          'School attendance': 'Presence de l etablissement',
          'People in scope': 'Utilisateurs du perimetre',
          'Active student records': 'Eleves actifs',
          'Attendance operations': 'Operations de presence',
          'Managed schools': 'Etablissements geres',
          'Global student records': 'Total global des eleves',
          'Global faculty count': 'Total global des enseignants',
          'Global payment volume': 'Volume global des paiements',
          'Pickup request approved.': 'Demande de recuperation approuvee.',
          'Pickup request rejected.': 'Demande de recuperation rejetee.',
          'Pickup request completed.': 'Demande de recuperation terminee.',
          'Scan failed.': 'Le scan a echoue.',
          'Scan recorded successfully.': 'Scan enregistre avec succes.',
        });
      default:
        return normalized;
    }
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (Locale supportedLocale) => supportedLocale.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
