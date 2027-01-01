// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lynomia Hub';

  @override
  String get navHome => 'Home';

  @override
  String get navMyWork => 'My Work';

  @override
  String get navDomains => 'Domains';

  @override
  String get navSearch => 'Search';

  @override
  String get navAccount => 'Account';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionClose => 'Close';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionSend => 'Send';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get actionLogin => 'Sign in';

  @override
  String get actionLogout => 'Sign out';

  @override
  String get actionLogoutAll => 'Sign out of all sessions';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionReject => 'Reject';

  @override
  String get actionShowAll => 'Show all';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateEmpty => 'Nothing to show';

  @override
  String get stateOffline => 'No internet connection';

  @override
  String get stateOfflineCached => 'You are offline — showing a cached copy';

  @override
  String get stateError => 'Something went wrong';

  @override
  String get stateSyncing => 'Syncing…';

  @override
  String stateLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get requiresConnection => 'Requires an internet connection';

  @override
  String get loginTitle => 'Sign in to Lynomia';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginInvalidEmail => 'Enter a valid email';

  @override
  String get loginRequired => 'This field is required';

  @override
  String get mfaTitle => 'Two-step verification';

  @override
  String get mfaHint => 'Enter the code from your authenticator app';

  @override
  String get mfaCode => 'Verification code';

  @override
  String get mfaExpired => 'Challenge expired — sign in again';

  @override
  String get stepUpTitle => 'Confirm your identity';

  @override
  String get stepUpPassword => 'Enter your password to continue';

  @override
  String get stepUpTotp => 'Enter your current verification code to continue';

  @override
  String get biometricUnlockTitle => 'Unlock Lynomia Hub';

  @override
  String get biometricUnlockReason => 'Unlock to access your session';

  @override
  String get biometricPrefTitle => 'Unlock with biometrics';

  @override
  String get biometricPrefSubtitle =>
      'Local lock on this device — nothing is sent to the server';

  @override
  String get sessionExpired => 'Session expired — sign in again';

  @override
  String get sessionRevoked =>
      'Your session is no longer valid — it was revoked from another device or by an admin';

  @override
  String get accountRestricted =>
      'Account restricted — contact your administrator';

  @override
  String get maintenanceTitle => 'Scheduled maintenance';

  @override
  String get maintenanceBody =>
      'The server is under temporary maintenance. Try again later.';

  @override
  String get lockdownTitle => 'Security lockdown';

  @override
  String get lockdownBody =>
      'Sign-in is temporarily suspended by a security decision.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'This app version is older than the minimum supported. Update to continue.';

  @override
  String get updateStoreButton => 'Open store';

  @override
  String get updateStoreNotConfigured =>
      'The store link is not configured yet — contact support for the latest version.';

  @override
  String get serverUnavailable => 'Could not reach the server';

  @override
  String get homeAttention => 'Needs your attention';

  @override
  String get homeDue => 'Due soon';

  @override
  String get homeMyTasks => 'My open tasks';

  @override
  String get homeProjects => 'My projects';

  @override
  String get homeRecent => 'Recent activity';

  @override
  String get homeApprovalsPending => 'Pending approvals';

  @override
  String get myWorkTitle => 'My Work';

  @override
  String get myWorkTasks => 'Tasks assigned to me';

  @override
  String get myWorkApprovals => 'Approvals';

  @override
  String get myWorkNotifications => 'Notifications';

  @override
  String get myWorkMessages => 'Messages';

  @override
  String get domainsTitle => 'Domains';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search everything you can see…';

  @override
  String get searchMinChars => 'Enter at least two characters';

  @override
  String get searchNoResults => 'No matching results';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSessions => 'Where your account is open';

  @override
  String get accountSessionCurrent => 'Current session';

  @override
  String get accountSessionRevoke => 'Revoke session';

  @override
  String get accountContext => 'Viewing context';

  @override
  String get accountContextCompany => 'Company';

  @override
  String get accountContextClient => 'Client';

  @override
  String get accountContextAll => 'All (no narrowing)';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountTheme => 'Appearance';

  @override
  String get accountThemeSystem => 'System';

  @override
  String get accountThemeLight => 'Light';

  @override
  String get accountThemeDark => 'Dark';

  @override
  String get accountSecurity => 'Security';

  @override
  String get accountNotificationPrefs => 'Notification preferences';

  @override
  String get accountPushStatus => 'Push notifications';

  @override
  String get pushNotConfigured =>
      'Not configured — requires push provider setup';

  @override
  String get pushRegistered => 'Enabled on this device';

  @override
  String get diagnosticsTitle => 'Developer diagnostics';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsUnreadOnly => 'Unread only';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'No conversations yet';

  @override
  String get messagesHint => 'Write a message…';

  @override
  String get messageDeleted => 'Message deleted';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentsEmpty => 'No comments yet';

  @override
  String get commentsHint => 'Add a comment…';

  @override
  String get commentInternal => 'Internal';

  @override
  String get commentPinned => 'Pinned';

  @override
  String get commentResolved => 'Resolved';

  @override
  String get approvalsTitle => 'Approvals';

  @override
  String get approvalsEmpty => 'No pending requests';

  @override
  String get approvalRejectReason => 'Rejection reason (optional)';

  @override
  String get approvalDecided => 'Your decision was recorded';

  @override
  String get approvalStale =>
      'The request is stale — the record changed after it was submitted. Refresh, then decide.';

  @override
  String get approvalQueued =>
      'This operation is approval-protected — your request was queued for approvers';

  @override
  String get approvalOpenTarget => 'Open target record';

  @override
  String get recordTitle => 'Record';

  @override
  String get recordOverview => 'Overview';

  @override
  String get recordFields => 'Fields';

  @override
  String get recordActions => 'Actions';

  @override
  String get recordComments => 'Comments';

  @override
  String get recordAttachments => 'Attachments';

  @override
  String get recordVersionConflictTitle => 'Version conflict';

  @override
  String recordVersionConflictBody(String server) {
    return 'Someone else edited this record after you opened it (server version $server). Refresh, then redo your edit.';
  }

  @override
  String get recordVersionConflictReload => 'Load server version';

  @override
  String get recordDeleteConfirm =>
      'Delete this record? It moves to the recycle bin.';

  @override
  String get recordDeleted => 'Moved to the recycle bin';

  @override
  String get recordSaved => 'Saved';

  @override
  String get recordCreated => 'Created';

  @override
  String get recordNotFound => 'Not found or outside your scope';

  @override
  String get recordNoAccess => 'You do not have access here';

  @override
  String get actionDestructiveConfirm =>
      'This action is hard to undo — continue?';

  @override
  String get actionNeedsApproval => 'An approval request will be queued';

  @override
  String get actionDone => 'Done';

  @override
  String get actionsEmpty =>
      'No actions available for the record\'s current state';

  @override
  String moduleSearchHint(String module) {
    return 'Search $module…';
  }

  @override
  String get moduleSort => 'Sort';

  @override
  String fieldRequired(String field) {
    return '$field is required';
  }

  @override
  String get fieldReadOnly => 'Read only';

  @override
  String get fieldSecretMasked => 'Secret value — not auto-copied';

  @override
  String get fieldNoValue => '—';

  @override
  String get fieldPickDate => 'Pick a date';

  @override
  String fieldPickReference(String module) {
    return 'Pick from $module';
  }

  @override
  String get fieldAttachmentViaTab =>
      'Files are managed from the attachments tab after saving';

  @override
  String get filesUpload => 'Upload file';

  @override
  String get filesCamera => 'Camera';

  @override
  String get filesGallery => 'Photo library';

  @override
  String get filesDocument => 'Documents';

  @override
  String filesUploading(String percent) {
    return 'Uploading $percent%';
  }

  @override
  String get filesUploadFailed => 'Upload failed';

  @override
  String get filesUploadDone => 'Uploaded and attached';

  @override
  String get filesDownload => 'Download';

  @override
  String get filesEmpty => 'No attachments';

  @override
  String get scannerTitle => 'Scanner';

  @override
  String get scannerHint => 'Point the camera at a QR code or barcode';

  @override
  String get scannerNotFound =>
      'No matching record for this code within your scope';

  @override
  String get trackingTitle => 'Field tracking';

  @override
  String get trackingStart => 'Start tracking';

  @override
  String get trackingEnd => 'End tracking';

  @override
  String get trackingActive => 'Active tracking session';

  @override
  String get trackingConsent =>
      'I agree to share my location during this visible session; it ends when I end it';

  @override
  String trackingPointsSent(int count) {
    return 'Points sent: $count';
  }

  @override
  String get trackingPermissionDenied =>
      'Location permission denied — enable it in system settings';

  @override
  String get errUnauthenticated => 'Incorrect sign-in credentials';

  @override
  String get errForbidden => 'You do not have permission for this operation';

  @override
  String get errNotFound => 'Not found or outside your scope';

  @override
  String get errValidation => 'Check the highlighted fields';

  @override
  String get errRateLimited => 'Too many attempts — wait a moment';

  @override
  String get errServer => 'Server error — try again later';

  @override
  String get errNetwork => 'Connection failed — check your network';

  @override
  String errRequestId(String id) {
    return 'Request ID: $id';
  }

  @override
  String unreadBadge(int count) {
    return '$count unread';
  }

  @override
  String get pinnedTitle => 'My pins';

  @override
  String get webOnlyDestination => 'Web destination — opens in the browser';

  @override
  String get confirmLogout => 'Sign out of this device?';

  @override
  String get confirmLogoutAll => 'Sign out of all devices and sessions?';

  @override
  String get portalTitle => 'Client portal';

  @override
  String get portalYourSpace => 'Your space';

  @override
  String get portalEngagements => 'Engagements';

  @override
  String get portalProjects => 'Projects';

  @override
  String get portalDocuments => 'Shared documents';

  @override
  String get portalInvoices => 'Invoices';

  @override
  String get portalConversations => 'Conversations';

  @override
  String get portalYourOrgs => 'Your organizations';

  @override
  String get portalEmptyWorld =>
      'Your account has no active access yet — contact your company representative';

  @override
  String get portalClientNote => 'Note for you';

  @override
  String get invoiceTotal => 'Total';

  @override
  String get invoicePaid => 'Paid';

  @override
  String get invoiceState => 'Status';

  @override
  String get invoiceDue => 'Due date';

  @override
  String get invoiceDate => 'Date';

  @override
  String get invoiceKind => 'Kind';

  @override
  String get projectProgress => 'Progress';

  @override
  String get projectStatus => 'Status';

  @override
  String get projectPriority => 'Priority';

  @override
  String get projectStart => 'Start date';

  @override
  String get projectLaunchExpected => 'Expected launch';

  @override
  String get projectLaunchActual => 'Actual launch';

  @override
  String get projectEngagement => 'Engagement';

  @override
  String get projectClient => 'Client';

  @override
  String get docCategory => 'Category';

  @override
  String get docNo => 'Document no.';

  @override
  String get docIssueDate => 'Issue date';

  @override
  String get docExpiry => 'Expiry date';

  @override
  String get docRenewal => 'Renewal';

  @override
  String get conversationWrite => 'Write a message…';

  @override
  String get conversationEmpty => 'No messages yet';

  @override
  String get activationTitle => 'Activate account';

  @override
  String activationIntro(String email) {
    return 'Create your password for $email';
  }

  @override
  String get activationOtp => 'Verification code (6 digits)';

  @override
  String get activationPassword => 'New password';

  @override
  String get activationPasswordConfirm => 'Confirm password';

  @override
  String get activationSubmit => 'Activate account';

  @override
  String get activationExpired =>
      'This activation link has expired — ask your company representative for a new invitation';

  @override
  String get activationDone =>
      'Your account is activated — sign in with your new password';

  @override
  String get activationPasswordMismatch => 'Passwords do not match';

  @override
  String get membersTitle => 'Client members';

  @override
  String get membersInvite => 'Invite member';

  @override
  String get membersEmail => 'Email';

  @override
  String get membersNameOptional => 'Name (optional)';

  @override
  String get membersRole => 'Role';

  @override
  String get membersRevoke => 'Revoke access';

  @override
  String get membersRevokeConfirm =>
      'Revoke this member\'s access? Suspension takes effect immediately.';

  @override
  String get membersChangeRole => 'Change role';

  @override
  String get membersInviteSent =>
      'Invitation sent as an activation message — no password is ever sent';

  @override
  String get membersStatusInvited => 'Invited';

  @override
  String get membersStatusActive => 'Active';

  @override
  String get membersStatusSuspended => 'Suspended';

  @override
  String get membersActivatedYes => 'Account activated';

  @override
  String get membersActivatedNo => 'Not activated yet';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleLead => 'Lead';

  @override
  String get roleTechnical => 'Technical';

  @override
  String get roleFinance => 'Finance';

  @override
  String get roleViewer => 'Viewer';

  @override
  String homeGreeting(String name) {
    return 'Hello $name';
  }

  @override
  String get homeTurn => 'Your turn';

  @override
  String homeTurnCount(int n) {
    return '$n waiting on you';
  }

  @override
  String homeLateCount(int n) {
    return '$n late';
  }

  @override
  String get homeClear => 'Nothing is waiting on you';

  @override
  String get homeClearHint =>
      'Every request or task that reaches you shows up here';

  @override
  String get homeNumbers => 'The business now';

  @override
  String homeNewWeek(int n) {
    return '$n this week';
  }

  @override
  String get homeAutomation => 'Automation, last 14 days';

  @override
  String homeAutomationRuns(int n) {
    return '$n runs';
  }

  @override
  String homeAutomationFailed(int n) {
    return '$n failed';
  }

  @override
  String get homeTasksByStatus => 'Tasks by status';

  @override
  String dayRuns(String day, int n, int m) {
    return '$day: $n succeeded, $m failed';
  }

  @override
  String get centersTitle => 'Operations centres';

  @override
  String get toolsTitle => 'My tools';

  @override
  String get flowsTitle => 'Flows';

  @override
  String get flowsAbout => 'What runs by itself and what broke';

  @override
  String get flowsEmpty => 'No flows match this filter';

  @override
  String get flowsAll => 'All';

  @override
  String get flowsOn => 'On';

  @override
  String get flowsOff => 'Off';

  @override
  String get flowsSearch => 'Search by flow name';

  @override
  String get flowTrigger => 'Starts when';

  @override
  String get flowCondition => 'Only if';

  @override
  String get flowRuns => 'Run history';

  @override
  String get flowRunsEmpty => 'This flow has not run yet';

  @override
  String get flowEnable => 'Turn flow on';

  @override
  String get flowDisable => 'Turn flow off';

  @override
  String get flowDisableBody =>
      'It will not run on new events until you turn it back on. Past runs stay as they are.';

  @override
  String get flowEnabledDone => 'Flow is on';

  @override
  String get flowDisabledDone => 'Flow is off';

  @override
  String flowRecent(int n) {
    return 'Last $n runs';
  }

  @override
  String get flowOpenRecord => 'Open record';

  @override
  String get flowNever => 'Never ran';

  @override
  String get loadMore => 'Load more';

  @override
  String get kpisTitle => 'KPIs';

  @override
  String get kpisAbout => 'Value, target and trend';

  @override
  String get kpisEmpty => 'No KPIs in your scope';

  @override
  String kpiTarget(String value) {
    return 'Target $value';
  }

  @override
  String kpiOwner(String name) {
    return 'Owner $name';
  }

  @override
  String get kpiOnTrack => 'On target';

  @override
  String get kpiWarn => 'Close';

  @override
  String get kpiOff => 'Off target';

  @override
  String get kpiNoData => 'No reading';

  @override
  String get integrationsTitle => 'Integrations';

  @override
  String get integrationsAbout => 'Health and last sync of each link';

  @override
  String integrationLastOk(String time) {
    return 'Last success $time';
  }

  @override
  String integrationLastFail(String time) {
    return 'Last failure $time';
  }

  @override
  String get securityTitle => 'Security centre';

  @override
  String get securityAbout => 'Checks, freezes and live sessions';

  @override
  String securityScore(int n) {
    return 'Security score $n of 100';
  }

  @override
  String get securityChecks => 'Checks';

  @override
  String get securityFix => 'Fix';

  @override
  String get securityFreezes => 'Instant freeze';

  @override
  String get securityFreezeBody =>
      'Takes effect for everyone at once, until you lift it.';

  @override
  String get securityFreeze => 'Freeze';

  @override
  String get securityUnfreeze => 'Lift freeze';

  @override
  String get securityFrozen => 'Frozen';

  @override
  String get securityRunning => 'Running';

  @override
  String get securitySessions => 'Sessions';

  @override
  String get securityLive => 'Live now';

  @override
  String get securityRevokeBody =>
      'This device is signed out at once and must log in again.';

  @override
  String get securityRevoked => 'Session revoked';

  @override
  String get activityTitle => 'Activity log';

  @override
  String get activityAbout => 'Who did what, and when';

  @override
  String get teamTitle => 'Team';

  @override
  String get teamAbout => 'Departments and who needs attention';

  @override
  String get teamAlerts => 'Needs your attention';

  @override
  String teamMembers(int n) {
    return '$n members';
  }

  @override
  String teamManager(String name) {
    return 'Manager $name';
  }

  @override
  String get workdayTitle => 'Workday';

  @override
  String get workdayAbout => 'Attendance and daily report';

  @override
  String get workdayCheckIn => 'Check in';

  @override
  String get workdayCheckOut => 'Check out';

  @override
  String get workdayMode => 'Where are you working today?';

  @override
  String get workdayShareLocation => 'Attach my location';

  @override
  String workdayIn(String time) {
    return 'In at $time';
  }

  @override
  String workdayOut(String time) {
    return 'Out at $time';
  }

  @override
  String get workdayNotYet => 'You have not checked in yet';

  @override
  String get workdayNoProfile =>
      'Your account is not linked to an employee file, so there is no attendance to record. Ask HR to link it.';

  @override
  String get workdayReport => 'Daily report';

  @override
  String get workdayReportNeeded => 'Required today';

  @override
  String get workdayReportSent => 'Sent';

  @override
  String get workdayReportWrite => 'Write report';

  @override
  String get workdayReportEmpty => 'Nothing written for today yet';

  @override
  String workdayDeadline(String time) {
    return 'Due by $time';
  }

  @override
  String get workdayPast => 'Past due';

  @override
  String workdayHours(String value) {
    return '$value h';
  }

  @override
  String get workdayChecked => 'Recorded';

  @override
  String get reportsTitle => 'Team reports';

  @override
  String get reportsAbout => 'Review what got done';

  @override
  String get reportsMine => 'Mine';

  @override
  String get reportsTeam => 'Team';

  @override
  String get reportsEmpty => 'No reports for this day';

  @override
  String reportsMissing(int n) {
    return '$n missing';
  }

  @override
  String get reportsAccept => 'Accept';

  @override
  String get reportsRevise => 'Request changes';

  @override
  String get reportsReopen => 'Reopen';

  @override
  String get reportsFeedback => 'What needs changing?';

  @override
  String get reportsReviewed => 'Review recorded';

  @override
  String get reportsNext => 'Next';

  @override
  String get reportsProblems => 'Blockers';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaAbout => 'Every date in your records, by day';

  @override
  String get agendaCalendar => 'Calendar';

  @override
  String get agendaAlerts => 'Expiring';

  @override
  String get agendaDayEmpty => 'Nothing on this day';

  @override
  String get agendaLate => 'Late';

  @override
  String get agendaWeek => 'Within a week';

  @override
  String get agendaMonth => 'Within a month';

  @override
  String get agendaAlertsEmpty => 'Nothing is expiring soon';

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String daysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get dueToday => 'Today';

  @override
  String get custodyTitle => 'My custody and documents';

  @override
  String get custodyAbout => 'Equipment issued to you and your documents';

  @override
  String get custodyAssets => 'Equipment';

  @override
  String get custodyDocs => 'Documents';

  @override
  String get custodyEmpty => 'No equipment issued to you';

  @override
  String get custodyDocsEmpty => 'No documents in your file';

  @override
  String get custodyPending => 'Waiting for you to confirm receipt';

  @override
  String get custodyAck => 'Confirm receipt';

  @override
  String get custodyAcked => 'Receipt confirmed';

  @override
  String get custodyHandover => 'Hand over';

  @override
  String get custodyRecover => 'Recover';

  @override
  String get custodyTo => 'To whom?';

  @override
  String get custodyNote => 'Note (optional)';

  @override
  String get inventoryTitle => 'Stocktake';

  @override
  String get inventoryAbout => 'Scan and reconcile assets';

  @override
  String get inventoryStart => 'Start a stocktake';

  @override
  String get inventoryStartBody =>
      'The current asset list is frozen, then matched against what you scan.';

  @override
  String get inventoryEmpty => 'No stocktakes yet';

  @override
  String get inventoryScan => 'Scan asset';

  @override
  String get inventoryCode => 'Asset code';

  @override
  String get inventoryReconcile => 'Reconcile';

  @override
  String get inventoryClose => 'Close session';

  @override
  String get inventoryCloseBody =>
      'The result is locked; no more scans are accepted.';

  @override
  String inventoryBy(String name) {
    return 'Started by $name';
  }

  @override
  String inventoryCounts(int n, int m) {
    return '$n assets, $m scans';
  }

  @override
  String get askTitle => 'Ask Hub';

  @override
  String get askAbout => 'Answers from your data, within your access';

  @override
  String get askHint => 'Ask a question…';

  @override
  String get askEmpty => 'Ask about anything you can see';

  @override
  String get askEmptyHint => 'For example: which invoices are late this month?';

  @override
  String get askSources => 'Sources';

  @override
  String get askThreads => 'Past conversations';

  @override
  String get askNew => 'New question';

  @override
  String get askThinking => 'Searching your data…';

  @override
  String get askDelete => 'Delete conversation';

  @override
  String get channelsTitle => 'Channels';

  @override
  String get channelsDirect => 'Direct';

  @override
  String get channelsAll => 'Channels and groups';

  @override
  String get channelsEmpty => 'You are not in any channel yet';

  @override
  String get channelsEmptyHint => 'Join one from the directory or create one';

  @override
  String get channelsDirectory => 'Channel directory';

  @override
  String get channelsDirectoryEmpty => 'No channels to join';

  @override
  String get channelsJoin => 'Join';

  @override
  String get channelsJoined => 'Joined';

  @override
  String get channelsNew => 'New channel';

  @override
  String get channelsNewGroup => 'New group';

  @override
  String get channelsName => 'Channel name';

  @override
  String get channelsPrivate => 'Private to people I invite';

  @override
  String get channelsMembers => 'Members';

  @override
  String get channelsAddMember => 'Add member';

  @override
  String get channelsRemoveMember => 'Remove member';

  @override
  String get channelsRemoveBody => 'They lose access to the channel at once.';

  @override
  String get channelsNotify => 'Notifications';

  @override
  String get channelsNotifyAll => 'All messages';

  @override
  String get channelsNotifyMentions => 'Mentions only';

  @override
  String get channelsNotifyMuted => 'Muted';

  @override
  String get channelsFavorite => 'Pin to top';

  @override
  String get channelsArchive => 'Archive channel';

  @override
  String get channelsArchiveBody =>
      'It disappears from members\' lists; its content is kept.';

  @override
  String get channelsLeave => 'Leave group';

  @override
  String get channelsPeople => 'Choose people';

  @override
  String get channelsFirstMessage => 'First message';

  @override
  String get channelsStart => 'Start group';

  @override
  String get channelsReadOnly => 'Read only in this channel';

  @override
  String get messageNew => 'New message';

  @override
  String get messageEdit => 'Edit message';

  @override
  String get messageEdited => 'edited';

  @override
  String get messageDelete => 'Delete message';

  @override
  String get messageDeleteBody =>
      'A \"message deleted\" marker stays in its place.';

  @override
  String get messageCopy => 'Copy';

  @override
  String get messageCopied => 'Copied';

  @override
  String get messageSave => 'Save for later';

  @override
  String get messageSaved => 'Saved';

  @override
  String get messageReply => 'Reply';

  @override
  String messageTyping(String name) {
    return '$name is typing…';
  }

  @override
  String get messageRead => 'Read';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedAbout => 'Messages and comments you kept';

  @override
  String get savedEmpty => 'Nothing saved yet';

  @override
  String get savedEmptyHint =>
      'Long-press any message, then choose \"Save for later\"';

  @override
  String get savedRemove => 'Remove from saved';

  @override
  String get savedGone => 'No longer available to you';

  @override
  String get commentPin => 'Pin';

  @override
  String get commentUnpin => 'Unpin';

  @override
  String get commentResolve => 'Mark resolved';

  @override
  String get commentReopen => 'Reopen';

  @override
  String get commentToTask => 'Turn into a task';

  @override
  String get commentToTaskDone => 'Task created';

  @override
  String get commentInternalToggle => 'Internal (hidden from client)';

  @override
  String commentReplyTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get searchRecords => 'Records';

  @override
  String get searchMessages => 'Messages';

  @override
  String get searchIntro => 'Search everything you can see';

  @override
  String get searchIntroHint => 'Records, names, numbers and messages';

  @override
  String get searchTryOther => 'Try a shorter word or a number';

  @override
  String recordEmptyFields(int n) {
    return 'Empty fields ($n)';
  }

  @override
  String get recordStage => 'Stage';

  @override
  String get recordNext => 'Next step';

  @override
  String get recordHistory => 'Version history';

  @override
  String recordVersion(int n) {
    return 'Version $n';
  }

  @override
  String get recordVersionCurrent => 'Current';

  @override
  String get recordRestoreVersion => 'Restore this version';

  @override
  String get recordRestoreBody =>
      'Field values return to what they were, recorded as a new version.';

  @override
  String recordChanged(String fields) {
    return 'Changed: $fields';
  }

  @override
  String get recordMore => 'More';

  @override
  String get recordShareLink => 'Copy link';

  @override
  String get recordShareDone => 'Link copied';

  @override
  String get leaveApprove => 'Approve leave';

  @override
  String get leaveReject => 'Reject leave';

  @override
  String get leaveReason => 'Reason';

  @override
  String get payTitle => 'Record payment';

  @override
  String get payAmount => 'Amount';

  @override
  String payRemaining(String value) {
    return 'Remaining $value';
  }

  @override
  String get payBank => 'Account';

  @override
  String get payDate => 'Payment date';

  @override
  String get payRef => 'Reference (optional)';

  @override
  String get payDone => 'Payment recorded';

  @override
  String get payTooMuch => 'Amount exceeds the remaining balance';

  @override
  String get payInvalid => 'Enter a valid amount';

  @override
  String get quoteSend => 'Send quote';

  @override
  String get quoteAccept => 'Mark quote accepted';

  @override
  String get purchaseReceive => 'Receive purchase';

  @override
  String listCount(int n) {
    return '$n records';
  }

  @override
  String get listFilterAll => 'All statuses';

  @override
  String get listEmpty => 'No records here yet';

  @override
  String get listEmptyFilter => 'No records match this filter';

  @override
  String get listNewest => 'Newest first';

  @override
  String get formDiscardTitle => 'Discard your changes?';

  @override
  String get formDiscardBody => 'Your changes are not saved yet.';

  @override
  String get formDiscard => 'Discard';

  @override
  String get formKeep => 'Keep editing';

  @override
  String get formRequired => 'Essentials';

  @override
  String formMore(int n) {
    return 'More details ($n)';
  }

  @override
  String get approvalWaiting => 'Waiting for your decision';

  @override
  String get approvalPath => 'Request path';

  @override
  String approvalRequested(String name) {
    return 'Requested by $name';
  }

  @override
  String get approvalSubmitted => 'Submitted';

  @override
  String get approvalDecision => 'Decision';

  @override
  String get approvalNoTurn => 'This decision is not yours';

  @override
  String get filesOnRecord => 'On this record';

  @override
  String get filesDelete => 'Delete file';

  @override
  String get filesDeleteBody =>
      'It is removed from the record and can no longer be downloaded.';

  @override
  String get filesDeleted => 'File deleted';

  @override
  String get filesOpenFailed => 'Could not save the file';

  @override
  String get filesScanPending => 'Scanning';

  @override
  String get filesInfected => 'Blocked: infected file';

  @override
  String get ticketsTitle => 'Support requests';

  @override
  String get ticketsEmpty => 'No support requests yet';

  @override
  String get ticketsNew => 'New request';

  @override
  String get ticketsSubject => 'Subject';

  @override
  String get ticketsBody => 'Describe what happened';

  @override
  String get ticketsPriority => 'Priority';

  @override
  String get ticketsSent => 'Request received';

  @override
  String get ticketsReply => 'Write a reply…';

  @override
  String get ticketsDuplicate => 'You already have a similar open request';

  @override
  String get ticketsSendAnyway => 'Send as a different request';

  @override
  String get sessionsOther => 'Other devices';

  @override
  String get timeNow => 'now';

  @override
  String timeMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String timeHours(int n) {
    return '${n}h ago';
  }

  @override
  String timeDays(int n) {
    return '${n}d ago';
  }

  @override
  String get launchPreparing => 'Preparing your workspace';

  @override
  String get loginSubtitle => 'Operations and automation in one place';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String domainItems(int n) {
    return '$n destinations';
  }

  @override
  String get webOpen => 'Opens in the browser';

  @override
  String get flowsFailed14 => 'failed in 14 days';

  @override
  String get securityScoreShort => 'out of 100';

  @override
  String get securityBad => 'need a fix';

  @override
  String get securityWarn => 'to watch';

  @override
  String get securityOk => 'in order';

  @override
  String agendaCount(int n) {
    return '$n entries';
  }

  @override
  String get filesSaved => 'File saved';

  @override
  String get messageYou => 'You';

  @override
  String inventoryProgress(int n, int m) {
    return '$n of $m found';
  }

  @override
  String get inventoryLive => 'Open session';

  @override
  String get inventoryItems => 'Session assets';

  @override
  String get inventoryScans => 'Latest scans';

  @override
  String get inventoryEnterCode => 'Enter code by hand';

  @override
  String get inventoryClosed => 'Closed';

  @override
  String get inventoryDone => 'Session reconciled';

  @override
  String get askIncomplete => 'Partial answer: some sources were incomplete';

  @override
  String askRows(int n) {
    return '$n records';
  }

  @override
  String get askHidden => 'Hidden because your access changed';

  @override
  String get savedOpen => 'Open in place';

  @override
  String get channelsRooms => 'Rooms';

  @override
  String get channelsGroups => 'Groups';

  @override
  String get channelsUnfavorite => 'Unpin';

  @override
  String get agendaPrevMonth => 'Previous month';

  @override
  String get agendaNextMonth => 'Next month';

  @override
  String get agendaOverflow => 'More entries exist than shown here';

  @override
  String get reportsTotal => 'Submitted';

  @override
  String get reportsPendingState => 'Awaiting review';

  @override
  String get reportsAcceptedState => 'Accepted';

  @override
  String get reportsReviseState => 'Needs changes';

  @override
  String get portalOpenTickets => 'My requests';

  @override
  String get scannerTorch => 'Torch';

  @override
  String get listAsFace => 'By nature';

  @override
  String get listAsRows => 'Rows';

  @override
  String get listEnd => 'That is everything';

  @override
  String get faceWhen => 'If';

  @override
  String get faceThen => 'Then';

  @override
  String get faceTo => 'To';

  @override
  String get faceLow => 'At reorder level';

  @override
  String get faceNoDate => 'No date';

  @override
  String faceOf(String total) {
    return 'of $total';
  }

  @override
  String get recordAbout => 'Details';

  @override
  String get recordLinks => 'Linked to';

  @override
  String get filesOpen => 'Open file';

  @override
  String get commentsWriteFirst => 'Start the discussion on this record';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get leaveDecide => 'Leave decision';

  @override
  String get leaveNoTurn => 'This decision is not yours';

  @override
  String get quoteSent => 'Quote sent';

  @override
  String get quoteEscalated => 'Above the sending limit; passed for approval';

  @override
  String get quoteAccepted => 'Acceptance recorded';

  @override
  String get purchaseReceived => 'Receipt recorded';

  @override
  String custodyHeld(String name) {
    return 'Held by $name';
  }

  @override
  String get formNothing => 'No changes to save';

  @override
  String get formSecretKeep => 'Leave empty to keep the current value';

  @override
  String formFix(int n) {
    return 'Check $n fields before saving';
  }

  @override
  String get fieldTagsHint => 'Type a tag, then press enter';

  @override
  String get fieldPick => 'Choose';

  @override
  String get fieldClear => 'Clear value';

  @override
  String get approvalStampOk => 'Approved';

  @override
  String get approvalStampNo => 'Rejected';

  @override
  String get approvalReason => 'Reason';

  @override
  String get approvalDue => 'Needed by';

  @override
  String get approvalNote => 'Decision note (optional)';

  @override
  String get approvalEditOp => 'Edits the record once approved';

  @override
  String get approvalDeleteOp => 'Deletes the record once approved';

  @override
  String approvalAbout(String type) {
    return '$type request';
  }

  @override
  String get notifNeedsYou => 'Need an action from you';

  @override
  String get notifNew => 'Unread';

  @override
  String get notifEarlier => 'Earlier';

  @override
  String get notifAll => 'All';

  @override
  String notifUnread(int n) {
    return 'Unread ($n)';
  }

  @override
  String get notifMute => 'Mute this kind';

  @override
  String notifMuted(String name) {
    return 'Muted: $name';
  }

  @override
  String get notifMarkRead => 'Mark as read';

  @override
  String get notifPrefs => 'What reaches you';

  @override
  String get notifPrefsHint =>
      'Muted kinds do not arrive; the records stay where they are.';

  @override
  String get notifNoTarget => 'For your information; no record to open';

  @override
  String get notifClear => 'Nothing new';

  @override
  String get workNow => 'Soonest';

  @override
  String get accountAppearance => 'Appearance and language';

  @override
  String get accountTools => 'Tools';

  @override
  String get accountLeave => 'Sign out';

  @override
  String get accountRole => 'Role';

  @override
  String get sessionsThis => 'This device';

  @override
  String sessionsActiveNote(String when) {
    return 'Last used $when';
  }

  @override
  String get sessionsEnd => 'End';

  @override
  String get sessionsEndBody => 'That device is signed out at once.';

  @override
  String get sessionsUnknown => 'Unidentified device';

  @override
  String get membersActive => 'Have access';

  @override
  String get membersInvited => 'Pending invitations';

  @override
  String get membersSuspended => 'Access withdrawn';

  @override
  String get membersEmpty => 'This client has no members yet';

  @override
  String get trackingIntro => 'Your location is shared only during a session';

  @override
  String get trackingIntroBody =>
      'You start it and you end it; the indicator stays visible while it runs.';

  @override
  String get trackingPending => 'Waiting to send';

  @override
  String get trackingSentLabel => 'Points sent';

  @override
  String trackingSince(String time) {
    return 'Started $time';
  }

  @override
  String get activationStepCode => 'Code';

  @override
  String get activationStepPassword => 'Password';

  @override
  String get activationStepDone => 'Sign in';

  @override
  String get portalDelivery => 'Project delivery';

  @override
  String get portalDueInvoices => 'Invoices due';

  @override
  String portalLaunch(String date) {
    return 'Launch $date';
  }

  @override
  String portalLaunched(String date) {
    return 'Launched $date';
  }

  @override
  String get portalUnpaid => 'Remaining';

  @override
  String get portalPaidAll => 'Paid in full';

  @override
  String portalInvoiceDue(String date) {
    return 'Due $date';
  }

  @override
  String get portalInvoicesEmpty => 'No invoices yet';

  @override
  String get portalProjectsEmpty => 'No projects yet';

  @override
  String get portalDocsEmpty => 'No documents shared with you yet';

  @override
  String get portalChatsEmpty => 'No conversations yet';

  @override
  String portalValid(String date) {
    return 'Valid until $date';
  }

  @override
  String portalExpired(String date) {
    return 'Expired $date';
  }

  @override
  String get ticketsOpen => 'Open';

  @override
  String get ticketsClosed => 'Closed';

  @override
  String get ticketsProject => 'Project';

  @override
  String get ticketsNoProject => 'No project';

  @override
  String get ticketsClient => 'Organisation';

  @override
  String get ticketsOpenExisting => 'Open the existing request';

  @override
  String searchOpenIn(String name) {
    return 'In $name';
  }

  @override
  String get searchGo => 'Go to';

  @override
  String get searchCreate => 'Create';

  @override
  String get ticketsReplies => 'Replies';

  @override
  String dateEnded(int n) {
    return 'Ended $n days ago';
  }

  @override
  String askRead(String label, int n) {
    return 'Read $label: $n records';
  }

  @override
  String get askYourData => 'your data';

  @override
  String get askWriting => 'Working through what it read…';

  @override
  String get channelsRole => 'Change role';

  @override
  String channelsRoleOf(String name) {
    return 'Role of $name';
  }

  @override
  String get channelsRoleOwner => 'Owner';

  @override
  String get channelsRoleModerator => 'Moderator';

  @override
  String get channelsRoleMember => 'Member';

  @override
  String get channelsRoleGuest => 'Guest';

  @override
  String get channelsRoleOwnerHint => 'Manages the channel and everyone in it';

  @override
  String get channelsRoleModeratorHint => 'Adds and removes members and guests';

  @override
  String get channelsRoleMemberHint => 'Reads and posts';

  @override
  String get channelsRoleGuestHint => 'Reads only';

  @override
  String get channelsRoleOwnerGrant =>
      'They will manage the channel as you do, and can change your role.';

  @override
  String get channelsRoleOwnerDrop => 'They will no longer manage the channel.';

  @override
  String get notificationChannelName => 'Lynomia Hub notifications';

  @override
  String get notificationChannelDescription =>
      'Messages, approvals and alerts from your workspace';

  @override
  String get pushPermissionDenied =>
      'Denied — enable notification permission in device settings';

  @override
  String get pushAwaitingToken => 'Configured — waiting for the device token';

  @override
  String get pushBannerDefaultTitle => 'New notification';

  @override
  String get pushBannerOpen => 'Open';

  @override
  String get pushTestReceived =>
      'Test notification received from the Mobile Platform center';

  @override
  String get notificationNoTarget => 'This notification has nothing to open';

  @override
  String get appVersionTitle => 'App version';

  @override
  String get updateAvailableTitle => 'A newer version is available';

  @override
  String get updateAvailableBody =>
      'Updating is optional for now — open the store';

  @override
  String get supportTitle => 'Support';

  @override
  String get pinsTitle => 'Pinned';

  @override
  String get pinsHint =>
      'What you pin here appears on your home screen, and in your sidebar on the web.';

  @override
  String pinsCount(int count, int max) {
    return '$count of $max pinned';
  }

  @override
  String get pinsFilter => 'Search destinations';

  @override
  String get pinsEdit => 'Edit';

  @override
  String get accountAbout => 'About';

  @override
  String stateOfflineSyncedAt(String when) {
    return 'Last synced $when';
  }

  @override
  String trackingUnsentTitle(int count) {
    return 'Points not sent: $count';
  }

  @override
  String get trackingUnsentBody =>
      'The server could not be reached. Collection has stopped and the points are kept while the app stays open: end again once you are back online, or end now without them.';

  @override
  String get trackingEndWithout => 'End without sending';

  @override
  String get trackingKeep => 'Keep them';

  @override
  String get trackingEnded => 'Tracking session ended';

  @override
  String get trackingStopped => 'Collection stopped, session not closed yet';

  @override
  String get trackingClosed =>
      'The server closed this session. Start a new one to continue.';

  @override
  String get trackingNoSignal =>
      'Location is unavailable. Check the device\'s location service.';

  @override
  String get workdayCheckedNoLocation =>
      'Recorded without location: it could not be read';

  @override
  String get attendanceAlreadyIn => 'You have already checked in today';

  @override
  String get attendanceOpenShift =>
      'You have an open shift from a previous day. Check out of it first.';

  @override
  String get attendanceNotIn => 'You have not checked in yet';

  @override
  String get attendanceAlreadyOut => 'You have already checked out';

  @override
  String get attendanceConsentRequired =>
      'Sending your location needs your explicit consent';

  @override
  String get groupAddPeople => 'Add people';

  @override
  String get groupForkExplain =>
      'This creates a new group with the current and new members and no earlier messages. This group stays as it is.';

  @override
  String get groupForkAction => 'Create group';

  @override
  String get groupForked => 'New group created';

  @override
  String get whyLeaveDecided => 'This request has been decided';

  @override
  String get whyLeaveSelf =>
      'This is your own request: your manager or HR decides it';

  @override
  String get whyLeaveNotDecider =>
      'The employee\'s manager or HR decides this request';

  @override
  String get whyPaySettled => 'Fully paid';

  @override
  String get whyPayDead =>
      'Payments cannot be recorded on a draft or cancelled document';

  @override
  String get whyCustodyNotHeld => 'No one holds this asset now';

  @override
  String get salesTitle => 'Company sales';

  @override
  String get salesAbout => 'What changed and where from';

  @override
  String salesUp(String name) {
    return '$name rose';
  }

  @override
  String salesDown(String name) {
    return '$name fell';
  }

  @override
  String salesFlat(String name) {
    return '$name did not change';
  }

  @override
  String salesUnknown(String name) {
    return '$name: comparison not available';
  }

  @override
  String get salesNow => 'This period';

  @override
  String get salesBefore => 'Compared with';

  @override
  String salesFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String get salesWhy => 'What made the difference';

  @override
  String get salesNoGroups => 'No breakdown for this period';

  @override
  String get salesCompany => 'Company';

  @override
  String get salesPeriod => 'Period';

  @override
  String get salesCompare => 'Against';

  @override
  String get salesMetric => 'Measure';

  @override
  String get salesSource => 'Where this figure comes from';

  @override
  String salesThrough(String at) {
    return 'Import complete up to $at';
  }

  @override
  String get salesDocs => 'Documents behind the figure';

  @override
  String get salesDocsEmpty => 'No documents in this period';

  @override
  String get salesDocsTotal => 'Total of these documents';

  @override
  String get salesDocsNoRate =>
      'Total not available: an exchange rate is missing';

  @override
  String get salesRefund => 'Refund';

  @override
  String get salesTaskOpen => 'Follow-up under way';

  @override
  String get salesTaskTaken =>
      'A colleague already has an open follow-up task for this company';

  @override
  String get salesProposed => 'A proposed task is waiting for you';

  @override
  String salesProposedNote(String from, String to) {
    return 'For $from to $to. It is not created until you approve it.';
  }

  @override
  String get salesOwnTask => 'Follow up this drop with a task';

  @override
  String get salesReview => 'Review and approve';

  @override
  String get salesCreateTask => 'Create task';

  @override
  String get salesReject => 'Reject proposal';

  @override
  String get salesRejectWhy => 'Reason for rejecting';

  @override
  String get salesRejected =>
      'Proposal rejected. It will not return for this same drop';

  @override
  String get salesTaskTitle => 'Task title';

  @override
  String get salesTaskWho => 'Assignee';

  @override
  String get salesTaskNobody => 'No one yet';

  @override
  String salesTaskDue(String date) {
    return 'Due: $date';
  }

  @override
  String get salesTaskCreated => 'Follow-up task created';

  @override
  String get salesTaskExists =>
      'This drop already has an open task; here it is';

  @override
  String get salesNone => 'No sales figures for your account';

  @override
  String get askFollowUp => 'Review the figures and follow up';

  @override
  String get askOpenFigures => 'Open the figures and documents';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get figuresSource => 'Where these figures come from';

  @override
  String get figuresNotThrough => 'When the last import completed is unknown';

  @override
  String figuresAsOf(String day) {
    return 'Last complete day: $day';
  }

  @override
  String get figuresOneTask =>
      'One task is created for this company, and it links back to these figures.';

  @override
  String get figuresLastTask => 'Previous follow-up';

  @override
  String get figuresTaskExists =>
      'This company already has an open follow-up; here it is';

  @override
  String booksHidden(String name) {
    return '$name: hidden from you';
  }

  @override
  String booksOverdueGross(String v) {
    return 'Overdue $v, before unmatched payments';
  }

  @override
  String get stockNoUnit => 'The source does not give a unit for this item.';

  @override
  String customersSubscribed(int n) {
    return 'Silent for long but on a running Odoo subscription, so not counted: $n.';
  }

  @override
  String get booksTitle => 'Company books';

  @override
  String get booksAbout => 'Profit, what we are owed and owe, and cash';

  @override
  String get booksProfit => 'Profit in the books';

  @override
  String get booksLoss => 'Loss in the books';

  @override
  String booksUnavailable(String name) {
    return '$name: not available';
  }

  @override
  String booksNoCompare(String why) {
    return 'No comparison: $why';
  }

  @override
  String booksAgainst(String from, String to) {
    return 'Against $from to $to';
  }

  @override
  String booksWas(String v) {
    return 'Was $v';
  }

  @override
  String get booksIncome => 'Income in the books';

  @override
  String get booksCost => 'Cost of sales';

  @override
  String get booksExpenses => 'Expenses';

  @override
  String get booksNet => 'Profit';

  @override
  String get booksNetLoss => 'Loss';

  @override
  String get booksNoGross =>
      'No cost of sales is posted in this period, so no gross profit is worked out.';

  @override
  String get booksUs => 'Owed to us';

  @override
  String get booksThem => 'We owe';

  @override
  String get booksReceivable => 'Receivables';

  @override
  String get booksPayable => 'Payables';

  @override
  String booksDayEnd(String day) {
    return 'At the end of $day';
  }

  @override
  String booksOverdue(String v) {
    return 'Overdue $v';
  }

  @override
  String booksUnapplied(String v) {
    return 'Includes $v of payments and credit notes not matched to their invoices yet.';
  }

  @override
  String booksLate(String days) {
    return 'Overdue for $days';
  }

  @override
  String get booksNotDue => 'Not due yet';

  @override
  String get booksCredit => 'Payments not matched yet';

  @override
  String booksAllParties(int n) {
    return 'All parties ($n)';
  }

  @override
  String booksOpenDocs(int n) {
    return 'Open the documents ($n)';
  }

  @override
  String get booksNamesHidden => 'Party names are not shown to your account.';

  @override
  String get booksNothingUs => 'Nothing was owed to us on that day.';

  @override
  String get booksNothingThem => 'We owed nothing on that day.';

  @override
  String get booksNothingHere =>
      'Nothing is open under this condition on that day.';

  @override
  String get booksCash => 'Cash in the books';

  @override
  String get booksReceipts => 'Collected from customers';

  @override
  String get booksStatements => 'Statements';

  @override
  String get booksStProfit => 'Income statement';

  @override
  String get booksStBalance => 'Balance sheet';

  @override
  String get booksStTrial => 'Trial balance';

  @override
  String get booksStCash => 'Cash movement';

  @override
  String booksIn(String cur) {
    return 'Amounts in $cur';
  }

  @override
  String get booksTrialEmpty =>
      'No account has a balance or movement up to this day.';

  @override
  String get booksLines => 'Ledger lines';

  @override
  String get booksLinesEmpty => 'No posted lines under these conditions.';

  @override
  String booksFromStart(String to) {
    return 'From the first entry to $to';
  }

  @override
  String get booksCashSides => 'The other side of cash entries';

  @override
  String get booksDebit => 'Debit';

  @override
  String get booksCredit2 => 'Credit';

  @override
  String get booksDebitLessCredit => 'Debit less credit';

  @override
  String booksShown(String what) {
    return 'Showing: $what';
  }

  @override
  String get booksShowAll => 'Show all';

  @override
  String get booksParties => 'Parties';

  @override
  String get booksDocuments => 'Documents';

  @override
  String get booksAll => 'All';

  @override
  String booksDue(String day) {
    return 'Due $day';
  }

  @override
  String booksOf(String v) {
    return 'Out of $v';
  }

  @override
  String get booksNegative =>
      'A negative figure is a payment or credit note not matched to its invoice yet.';

  @override
  String get booksReceiptsEmpty =>
      'No customer payment in this period. This zero was read from the source.';

  @override
  String get booksUnclear => 'May be an internal transfer';

  @override
  String get booksSourceNote =>
      'Posted entries as imported from Odoo, read only. Entries recorded in Hub are not included.';

  @override
  String get stockTitle => 'Stock running out';

  @override
  String get stockAbout => 'From Odoo stock, sales and purchase orders';

  @override
  String stockNeeds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items need a decision',
      one: '1 item needs a decision',
      zero: 'No item needs a decision now',
    );
    return '$_temp0';
  }

  @override
  String get stockQtyUnknown => 'Quantities are unknown';

  @override
  String stockRateUnknown(String why) {
    return 'Selling rate is unknown: $why. Only quantities are shown.';
  }

  @override
  String stockOrdersUnknown(String why) {
    return 'What was ordered from suppliers is unknown: $why. So no quantity is suggested, and items that may be on the way are not judged.';
  }

  @override
  String get stockNone => 'The source has no stocked items for this company.';

  @override
  String get stockNoneState => 'No item is in this state.';

  @override
  String stockNotJudged(int n) {
    return 'Unknown, not judged: $n';
  }

  @override
  String get stockScale =>
      'The bar is the days the free stock lasts. The mark is the lead time of a new order, or the next delivery if that is unknown. The scale is 60 days.';

  @override
  String stockFree(String v) {
    return 'Available $v';
  }

  @override
  String stockRate(String v) {
    return 'Sells $v a day';
  }

  @override
  String stockComing(String v) {
    return 'On the way $v';
  }

  @override
  String stockComingOn(String v, String day) {
    return '$v on the way, arriving $day';
  }

  @override
  String stockComingLate(String v) {
    return '$v on the way, past its date';
  }

  @override
  String stockClass(String c) {
    String _temp0 = intl.Intl.selectLogic(c, {
      'A': 'Class A',
      'B': 'Class B',
      'C': 'Class C',
      'other': 'No contribution',
    });
    return '$_temp0';
  }

  @override
  String get stockOut => 'No stock';

  @override
  String get stockNoSales => 'No sales in 90 days';

  @override
  String stockOrder(String v) {
    return 'Order about $v';
  }

  @override
  String get stockOwnTask => 'Follow up what is running out';

  @override
  String get stockProposedNote =>
      'Proposed by the stock watch from items that run out before supply arrives. It is not created until you approve it.';

  @override
  String get stockRejected =>
      'Proposal rejected. It will not return for the same items';

  @override
  String get stockHow => 'How it is worked out';

  @override
  String get stockHowFree =>
      'Available: all internal locations less what is reserved.';

  @override
  String get stockHowRate =>
      'Daily sales: quantity on confirmed orders over the last 90 complete days. Days without stock pull the rate below real demand.';

  @override
  String stockHowLead(String v) {
    return 'Lead time: from order day to planned day on three fully received orders, otherwise from settings: $v.';
  }

  @override
  String get stockLeadUnset => 'not set';

  @override
  String stockHowSuggest(String safety, String order) {
    return 'Suggestion: enough for the lead time, a reserve of $safety and an order period of $order, less available stock and what is on the way. An order on its way counts only if it arrives before stock runs out and lasts through the lead time. No purchase order is created here.';
  }

  @override
  String stockUnclassified(int n) {
    return 'Sold, but the source does not say if stocked, so not listed: $n';
  }

  @override
  String stockRunsOut(String day) {
    return 'Runs out around $day';
  }

  @override
  String get stockOutNow => 'Nothing available now';

  @override
  String get stockWhenUnknown => 'When it runs out: unknown';

  @override
  String get stockLasts => 'of stock left';

  @override
  String stockGap(String days) {
    return '$days without stock before supply arrives';
  }

  @override
  String stockArrivesOn(String day) {
    return 'Supply arrives $day';
  }

  @override
  String stockIfOrdered(String days) {
    return 'If ordered today it arrives in $days';
  }

  @override
  String stockSuggestWhy(String lead, String safety, String order) {
    return 'Covers a lead time of $lead, a reserve of $safety and an order period of $order, after available stock and what is on the way.';
  }

  @override
  String stockNoSuggest(String why) {
    return 'No suggested quantity: $why.';
  }

  @override
  String get stockOnHand => 'In internal locations';

  @override
  String get stockReserved => 'Reserved';

  @override
  String get stockAvailable => 'Available';

  @override
  String stockSold(String days) {
    return 'Sold in $days';
  }

  @override
  String get stockDaily => 'Daily sales';

  @override
  String get stockIncoming => 'Ordered, not received';

  @override
  String get stockLead => 'Planned lead time';

  @override
  String stockLeadItem(int n) {
    return 'From fully received orders for this item: $n';
  }

  @override
  String stockLeadVendor(int n) {
    return 'From fully received orders from its last supplier: $n';
  }

  @override
  String get stockLeadSetting => 'From settings';

  @override
  String get stockUnknown => 'Unknown';

  @override
  String get stockPurchases => 'Purchase orders not fully received';

  @override
  String get stockPurchasesNone =>
      'No confirmed purchase order is waiting to arrive.';

  @override
  String stockDead(String v) {
    return '$v of these are more than 60 days past their date, so they are not counted on.';
  }

  @override
  String stockReceived(String a, String b) {
    return '$a of $b received';
  }

  @override
  String stockPlanned(String day) {
    return 'Planned $day';
  }

  @override
  String get stockNoPlan => 'No planned day';

  @override
  String get stockWhere => 'Where it is';

  @override
  String get stockWhereNone =>
      'It has no stock in any location. It is a stocked item, so its balance is zero.';

  @override
  String get stockNoPlace => 'Unnamed location';

  @override
  String stockHeld(String v) {
    return '$v reserved';
  }

  @override
  String get stockSalesDocs => 'Sales orders behind this rate';

  @override
  String get customersTitle => 'Customers we may lose';

  @override
  String get customersAbout => 'Segments, and who stopped buying';

  @override
  String get customersHidden =>
      'Customer names are hidden from your account, so only counts and totals are shown.';

  @override
  String customersLapsed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n regular customers stopped buying',
      one: '1 regular customer stopped buying',
      zero: 'No regular customer has stopped buying',
    );
    return '$_temp0';
  }

  @override
  String customersImportant(int n) {
    return '$n of them among the biggest buyers';
  }

  @override
  String get customersLapsedUnknown => 'Who stopped buying: unknown';

  @override
  String get customersRule =>
      'Each customer is measured by their own rhythm: three times their usual gap since the last order, at least two weeks, and longer than any earlier break.';

  @override
  String customersBase(int r, int i) {
    return 'Regular buyers in the last two years: $r. Too few orders to judge: $i.';
  }

  @override
  String customersEvery(String days) {
    return 'Usually every $days';
  }

  @override
  String get customersSilentShort => 'without buying';

  @override
  String get customersBig => 'Among the biggest buyers';

  @override
  String customersBought(String v) {
    return 'Bought $v in two years';
  }

  @override
  String get customersBars =>
      'The bar is days of silence; the mark is the usual gap. Silence does not mean the customer left: an order may not be confirmed yet, or they bought through another company.';

  @override
  String customersAllLapsed(int n) {
    return 'Everyone who stopped ($n)';
  }

  @override
  String get customersOwnTask => 'Follow up who stopped';

  @override
  String get customersProposedNote =>
      'Proposed by the customer watch from open cases. It is not created until you approve it.';

  @override
  String get customersRejected =>
      'Proposal rejected. It will not return for the same cases';

  @override
  String customersYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n customers bought in the year',
      one: '1 customer bought in the year',
      zero: 'No one bought this year',
    );
    return '$_temp0';
  }

  @override
  String get customersSegUnknown => 'Customer segments: not available';

  @override
  String get customersSegNone =>
      'No confirmed orders under a customer name in the past year. This zero was read from the source.';

  @override
  String customersSegNote(String from, String to, String v) {
    return 'From $from to $to, $v in total before tax. The bar is the segment’s share of sales.';
  }

  @override
  String customersUnnamed(String v) {
    return '$v of it has no customer recorded.';
  }

  @override
  String customersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n customers',
      one: '1 customer',
      zero: '0 customers',
    );
    return '$_temp0';
  }

  @override
  String customersSegEmpty(String names) {
    return 'No customers now: $names';
  }

  @override
  String get customersSubsNote =>
      'What Odoo works out per month on running subscriptions. It is not Hub’s recurring revenue and is not added to it.';

  @override
  String customersUnpriced(int n) {
    return 'Running without an amount in the source, not in the total: $n';
  }

  @override
  String customersUndated(int n) {
    return 'Closed without an end day in the source, so not under “ended”: $n';
  }

  @override
  String get customersSourceNote =>
      'Confirmed sales orders as imported from Odoo, read only, before tax. Documents recorded in Hub are not included.';

  @override
  String get customersSales => 'Company sales by customer';

  @override
  String customersLast(String day) {
    return 'Last order $day';
  }

  @override
  String customersOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders',
      one: '1 order',
      zero: '0 orders',
    );
    return '$_temp0';
  }

  @override
  String get customersListEmpty => 'Nothing in this list now.';

  @override
  String subsStarts(String day) {
    return 'Started $day';
  }

  @override
  String subsEnds(String day) {
    return 'Ends $day';
  }

  @override
  String get subsNoEnd => 'No end date';

  @override
  String subsNext(String day) {
    return 'Next invoice $day';
  }

  @override
  String get subsMonthly => 'a month';

  @override
  String booksPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments',
      one: '1 payment',
      zero: 'no payments',
    );
    return '$_temp0';
  }

  @override
  String booksDocsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documents',
      one: '1 document',
      zero: 'no documents',
    );
    return '$_temp0';
  }

  @override
  String get wfTitle => 'Digital employees';

  @override
  String get wfAbout =>
      'What they are doing, what waits for a person, and stopping them';

  @override
  String get wfIntro => 'They read and write drafts. A person decides.';

  @override
  String get wfDigital => 'Digital employee';

  @override
  String wfOffAll(String why) {
    return 'Not working now: $why';
  }

  @override
  String wfOff(String why) {
    return 'Not working now: $why';
  }

  @override
  String wfHeldCompany(String company) {
    return 'Digital employees at $company are stopped';
  }

  @override
  String get wfHeldAll => 'All digital employees are stopped';

  @override
  String get wfHeldOne => 'Work is stopped';

  @override
  String wfHeldWide(String scope) {
    return 'This stop covers: $scope';
  }

  @override
  String wfHeldBy(String by) {
    return 'Ordered by $by';
  }

  @override
  String get wfLift => 'Lift the stop';

  @override
  String get wfLiftWhy => 'Reason for lifting it';

  @override
  String get wfLifted => 'The stop was lifted';

  @override
  String get wfWaiting => 'Waiting for a person';

  @override
  String get wfHiddenTask => 'A task you cannot see';

  @override
  String get wfCrew => 'Who they are';

  @override
  String wfResponsible(String name) {
    return 'Responsible: $name';
  }

  @override
  String get wfNoResponsible =>
      'No one is responsible until the terms are approved';

  @override
  String get wfHeld => 'Stopped';

  @override
  String get wfIdle => 'Not working now';

  @override
  String get wfNoWork => 'No work in hand';

  @override
  String wfWaitingN(int n) {
    return 'Needs a person: $n';
  }

  @override
  String get wfRetired => 'No longer working';

  @override
  String wfMonth(String v) {
    return '$v this month';
  }

  @override
  String wfMonthOf(String v, String cap) {
    return '$v this month, limit $cap';
  }

  @override
  String wfUsd(String v) {
    return '$v USD';
  }

  @override
  String wfUnknownCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n calls with an unknown cost',
      one: '1 call with an unknown cost',
      zero: 'No calls with an unknown cost',
    );
    return '$_temp0';
  }

  @override
  String get wfStop => 'Stop this work';

  @override
  String get wfStopWider => 'Stop more than one';

  @override
  String wfStopTitle(String who) {
    return 'Stop $who';
  }

  @override
  String get wfStopWhy => 'Reason for stopping';

  @override
  String get wfStopNow => 'Stop now';

  @override
  String get wfStopped => 'Work is stopped';

  @override
  String get wfEmpty => 'No digital employees you can see';

  @override
  String get wfEmptyHint =>
      'The feature is turned on for each company in the features center. Their terms are then written in Hub on the web.';

  @override
  String wfAt(String role, String company) {
    return '$role at $company';
  }

  @override
  String wfDraftTerms(int n) {
    return 'Terms waiting for approval, version $n';
  }

  @override
  String get wfDraftMine =>
      'The decision is yours. Read and approve them in Hub on the web.';

  @override
  String get wfDraftOther =>
      'They are approved in Hub on the web, and do not apply before that.';

  @override
  String get wfWork => 'Work';

  @override
  String get wfNoRuns => 'No task has been given yet.';

  @override
  String wfRound(int n) {
    return 'Round $n';
  }

  @override
  String get wfByItself => 'Started by itself';

  @override
  String wfTerms(int n) {
    return 'Terms in force, version $n';
  }

  @override
  String get wfTermsReads => 'What it reads';

  @override
  String get wfTermsLevel => 'Level of independence';

  @override
  String get wfTermsCadence => 'When it starts by itself';

  @override
  String get wfTermsCap => 'Cost limit';

  @override
  String wfTermsCaps(String run, String month) {
    return '$run per round, $month per month';
  }

  @override
  String get wfTermsGuide => 'Instructions';

  @override
  String wfTermsWritten(String by) {
    return 'Written by $by';
  }

  @override
  String wfTermsApproved(String by, String day) {
    return 'Approved by $by on $day';
  }

  @override
  String get wfCost => 'Cost';

  @override
  String wfCostTotal(String v) {
    return 'Since it started: $v';
  }

  @override
  String get wfTaskTitle => 'Digital employee’s work';

  @override
  String get wfOpenTask => 'Open the task';

  @override
  String wfAsked(String note) {
    return 'Asked to fix: $note';
  }

  @override
  String get wfHiddenDraft =>
      'It wrote a draft from sources you cannot see or that are no longer available, so it is not shown to you.';

  @override
  String wfUntil(String day) {
    return 'Figures up to $day';
  }

  @override
  String get wfSources => 'Sources';

  @override
  String get wfNoSource => 'no source';

  @override
  String get wfProposed => 'Suggested follow-up';

  @override
  String get wfProposedWeb =>
      'Approve or reject the suggestion in Hub on the web.';

  @override
  String wfDecided(String name) {
    return 'Decided by $name';
  }

  @override
  String wfRoundCost(String v) {
    return 'This round cost $v';
  }

  @override
  String get wfAccept => 'Accept and complete the task';

  @override
  String get wfAcceptAsk => 'Accept the draft?';

  @override
  String wfAcceptBody(String task) {
    return 'This completes the task “$task”.';
  }

  @override
  String get wfAcceptDo => 'Accept';

  @override
  String get wfAccepted => 'Draft accepted, task complete';

  @override
  String get wfReturn => 'Send back with a reason';

  @override
  String get wfReturnWhy => 'What is missing?';

  @override
  String get wfReturnDo => 'Send it back';

  @override
  String get wfReturned => 'Sent back. A new round starts';

  @override
  String get wfRestartWeb =>
      'This needs a person: restart it in Hub on the web.';

  @override
  String get wfEarlier => 'Earlier rounds';

  @override
  String get wfNoRounds => 'No round has started yet';

  @override
  String get wfNotDigital => 'This task is not with a digital employee';

  @override
  String get planTitle => 'Strategic plan';

  @override
  String get planAbout => 'Where we are today, what is late, and reviewing it';

  @override
  String get planAllCompanies => 'All companies';

  @override
  String get planNone => 'No plan yet';

  @override
  String get planWeb => 'Plans are written and approved in Hub on the web.';

  @override
  String get planAll => 'Plans';

  @override
  String get planOthers => 'Drafts and plans that ended';

  @override
  String planVersion(int n) {
    return 'Version $n';
  }

  @override
  String planOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String planGone(String n) {
    return '$n% of the time has passed';
  }

  @override
  String get planAim => 'Where we want to be';

  @override
  String get planDraft =>
      'This is a draft, not approved yet. Its figures come from the records now.';

  @override
  String get planWaiting =>
      'This version is waiting for approval. Its figures come from the records now.';

  @override
  String get planEnded => 'This plan has ended. It is here to read.';

  @override
  String get planLate => 'What is late';

  @override
  String get planRest => 'The rest of the plan';

  @override
  String get planLines => 'What is in the plan';

  @override
  String get planScale =>
      'The bar is what has been achieved. The mark is what an even pace would have reached.';

  @override
  String planPct(String n) {
    return '$n% achieved';
  }

  @override
  String planPctExpected(String n, String m) {
    return '$n% achieved, $m% expected';
  }

  @override
  String planPct1(String n) {
    return '$n%';
  }

  @override
  String planOf(String value, String target) {
    return '$value of $target';
  }

  @override
  String planDue(String day) {
    return 'Due $day';
  }

  @override
  String planWasDue(String day) {
    return 'Was due $day';
  }

  @override
  String planStarts(String day) {
    return 'Starts $day';
  }

  @override
  String planSaid(String why) {
    return 'Why: $why';
  }

  @override
  String get planHow => 'How it is worked out';

  @override
  String get planMeasured => 'Measured';

  @override
  String get planByHand => 'Entered by hand';

  @override
  String get planMixed => 'Partly measured, partly entered by hand';

  @override
  String planChanged(String day) {
    return 'Last changed $day';
  }

  @override
  String planAsOf(String day) {
    return 'Up to $day';
  }

  @override
  String planProject(String name) {
    return 'Project: $name';
  }

  @override
  String get planParts => 'The results it is worked out from';

  @override
  String planPart(String value, String start, String target) {
    return '$value now, from $start to $target';
  }

  @override
  String get planPartNew => 'Added after approval, not counted';

  @override
  String planPartWeight(String n) {
    return 'Weight $n';
  }

  @override
  String get planOpenGoal => 'Open the goal';

  @override
  String get planOpenProject => 'Open the project';

  @override
  String get planReviewDue => 'The review is due';

  @override
  String get planReviewStart => 'Review the plan';

  @override
  String get planReviewToday => 'Record today’s review';

  @override
  String get planReviewNote =>
      'Today’s figures are kept as they are, for comparison.';

  @override
  String planReviewWas(String day) {
    return 'It was due $day.';
  }

  @override
  String planReviewNext(String day) {
    return 'Next review: $day.';
  }

  @override
  String get planReviewNoDate => 'No date is set for the next review.';

  @override
  String get planReviews => 'Reviews';

  @override
  String get planReviewsNone => 'Not reviewed yet.';

  @override
  String get planReviewTitle => 'Plan review';

  @override
  String planReviewOf(String day) {
    return 'Review of $day';
  }

  @override
  String get planReviewFixed => 'With that day’s figures. It cannot be edited.';

  @override
  String get planWhy => 'Why is it late?';

  @override
  String get planWhyMissing => 'Write why it is late';

  @override
  String get planSummary => 'Review summary';

  @override
  String get planSummaryHint => 'Your conclusion, if any';

  @override
  String get planNextHead => 'Next review';

  @override
  String planNextOn(String day) {
    return 'Next review: $day.';
  }

  @override
  String get planNextLater => 'Choose a day after today.';

  @override
  String get planSetNext => 'Set its date';

  @override
  String get planNoNext => 'No date';

  @override
  String get planSave => 'Save the review';

  @override
  String get planSaved => 'The review was saved';

  @override
  String get planMoved =>
      'The plan’s figures have changed. Write why the added lines are late.';

  @override
  String get planCannotReview => 'There is no review to record now.';

  @override
  String get planDecision => 'Decision';

  @override
  String get planNoDecision => 'You see no decision on this review.';

  @override
  String get planBuilt => 'What it is built on';

  @override
  String planAnalysis(int n, int m) {
    return 'The analysis has $n points, $m with evidence that can be opened. The rest is opinion or has no evidence.';
  }

  @override
  String get planNoAnalysis => 'No analysis has been written yet.';

  @override
  String get planAround => 'What is around us';

  @override
  String hoursN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
      zero: '0 hours',
    );
    return '$_temp0';
  }

  @override
  String minutesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
      zero: '0 minutes',
    );
    return '$_temp0';
  }

  @override
  String hoursMinutes(String h, String m) {
    return '$h $m';
  }

  @override
  String get dutiesTitle => 'Compliance';

  @override
  String get dutiesAbout =>
      'What is overdue, what lacks evidence, and the risks';

  @override
  String get dutyTabWeek => 'This week';

  @override
  String get dutyTabAll => 'Obligations';

  @override
  String get dutyTabRisks => 'Risks';

  @override
  String get dutyWeekHead => 'Needs a decision this week';

  @override
  String get dutyWeekClear => 'Nothing is late or due within a week.';

  @override
  String get dutyWeekBlank =>
      'No obligation or risk is recorded for this company yet.';

  @override
  String get dutyIncomplete => 'Incomplete';

  @override
  String dutyAsk(String act) {
    return 'To do: $act';
  }

  @override
  String dutyOwner(String name) {
    return 'Owner: $name';
  }

  @override
  String get dutyAll => 'All';

  @override
  String get dutyJudged =>
      'Hub works out the status from the evidence, how long it is valid and the due date, not from what was written in the record.';

  @override
  String get dutyNone => 'No obligations are recorded for this company.';

  @override
  String get dutyNoneHere => 'No obligation has this status.';

  @override
  String dutyEvery(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'repeats every $n months',
      one: 'repeats every month',
    );
    return '$_temp0';
  }

  @override
  String get dutyWebOnly =>
      'Procedures and the calendar are in Hub on the web.';

  @override
  String get dutyOwnTask => 'Follow up what needs work with a task';

  @override
  String get dutyProposedNote =>
      'Proposed by the morning watch from what is on this screen. It is not created until you approve it.';

  @override
  String get riskNone => 'No open risk is recorded for this company.';

  @override
  String get riskExposure => 'Known exposure';

  @override
  String riskNoAmount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n risks have no known amount.',
      one: '1 risk has no known amount.',
    );
    return '$_temp0';
  }

  @override
  String get riskApart => 'Each currency on its own, not converted.';

  @override
  String riskScore(int n, String band) {
    return '$n of 16, $band';
  }

  @override
  String get riskUnscored => 'Not assessed';

  @override
  String riskWeighed(String likelihood, String severity) {
    return 'Likelihood $likelihood, impact $severity';
  }

  @override
  String get riskNoBasis => 'source not stated';

  @override
  String riskControls(String text) {
    return 'Controls: $text';
  }

  @override
  String riskReview(String day) {
    return 'Review on $day';
  }

  @override
  String riskReviewWas(String day) {
    return 'Review was due $day';
  }

  @override
  String riskShown(int n, int total) {
    return 'Showing $n of $total, highest score first.';
  }

  @override
  String get dutyPageTitle => 'Evidence';

  @override
  String get riskPageTitle => 'Risk evidence';

  @override
  String get dutyImpact => 'What a breach leads to';

  @override
  String dutySource(String text) {
    return 'Source: $text';
  }

  @override
  String get proofHead => 'Evidence';

  @override
  String get proofNone => 'No evidence attached yet.';

  @override
  String get proofWithheld =>
      'There is also evidence your access does not let you see.';

  @override
  String proofDated(String day) {
    return 'Dated $day';
  }

  @override
  String proofAdded(String day) {
    return 'Attached $day';
  }

  @override
  String proofValid(String day) {
    return 'Valid until $day';
  }

  @override
  String get proofNoEnd => 'No end date';

  @override
  String get proofAdd => 'Attach evidence';

  @override
  String get proofOpenRecord => 'Open the record';

  @override
  String get proofWeb =>
      'Withdraw evidence, or link a record as evidence, from Hub on the web.';

  @override
  String get riskClosure =>
      'A risk is not closed without evidence that it is gone or reduced.';

  @override
  String get proofFormTitle => 'Attach evidence';

  @override
  String get proofFile => 'File';

  @override
  String get proofFileOther => 'Choose another';

  @override
  String get proofFileMissing => 'Choose the file first';

  @override
  String get proofIssued => 'Document date';

  @override
  String get proofUntil => 'Valid until';

  @override
  String get proofDatesHint =>
      'Fill in at least one: a file with no date does not count as evidence.';

  @override
  String get proofDateMissing => 'Choose the document date or its end date';

  @override
  String get proofIssuedLate => 'It cannot be after today';

  @override
  String get proofUntilPast =>
      'It has expired, so it will not count as valid evidence.';

  @override
  String get proofNextDue => 'Next due date';

  @override
  String get proofNextHint =>
      'If you renewed it: the obligation’s due date moves to this day.';

  @override
  String get proofNextLater => 'It must be after today';

  @override
  String get proofNote => 'Note';

  @override
  String get proofSend => 'Attach file';

  @override
  String get proofSaved => 'File attached as evidence';

  @override
  String get proofNoAccess =>
      'Could not open it. Check the app’s permission in your device settings.';

  @override
  String get proofTooBig =>
      'The file is too large to send in one go. Choose a smaller copy.';

  @override
  String get proofCannot => 'Your access does not let you attach evidence.';

  @override
  String get contTitle => 'Continuity plans';

  @override
  String get contAbout =>
      'What to do when a service stops, and its last exercise';

  @override
  String get contNone => 'This company has no continuity plan.';

  @override
  String get contWeb => 'Plans are written and approved in Hub on the web.';

  @override
  String get contPlan => 'Continuity plan';

  @override
  String get contRto => 'Recovery time';

  @override
  String get contRpo => 'Most data lost';

  @override
  String get contEvery => 'Between exercises';

  @override
  String contNext(String day) {
    return 'Next exercise $day';
  }

  @override
  String contNextWas(String day) {
    return 'Exercise was due $day';
  }

  @override
  String contLast(String day, String outcome) {
    return 'Last exercise $day: $outcome';
  }

  @override
  String get contNever => 'Not exercised yet';

  @override
  String get contDeps => 'Depends on';

  @override
  String get contDepsNote =>
      'The bar is how long each one takes to recover. The mark is the plan’s own time.';

  @override
  String get contSlower => 'Slower than the plan';

  @override
  String get contDepNoTime => 'Recovery time not written';

  @override
  String contDepsHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more are hidden from your account.',
      one: '1 more is hidden from your account.',
    );
    return '$_temp0';
  }

  @override
  String get contDepsNone => 'Nothing is linked to it.';

  @override
  String contSlowerN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dependencies are slower than the plan',
      one: '1 dependency is slower than the plan',
    );
    return '$_temp0';
  }

  @override
  String get contHidden => 'Hidden from you';

  @override
  String get contExercises => 'Exercises';

  @override
  String contOnVersion(int n) {
    return 'On version $n';
  }

  @override
  String contTook(String time) {
    return 'Time to recover: $time';
  }

  @override
  String get contInTime => 'within the plan’s time';

  @override
  String get contOverTime => 'slower than the plan’s time';

  @override
  String contFound(String text) {
    return 'What it revealed: $text';
  }

  @override
  String get contRecord => 'Record an exercise';

  @override
  String get contDraft =>
      'Not approved yet, so it is not relied on and no exercise is recorded for it.';

  @override
  String get exTitle => 'Record exercise';

  @override
  String get exDay => 'Exercise day';

  @override
  String get exKind => 'Type';

  @override
  String get exOutcome => 'Result';

  @override
  String get exKindMissing => 'Choose the type';

  @override
  String get exOutcomeMissing => 'Choose the result';

  @override
  String get exTook => 'How long until work was back';

  @override
  String get exTookHint => 'Leave it empty if it was not measured.';

  @override
  String get exHours => 'Hours';

  @override
  String get exMinutes => 'Minutes';

  @override
  String get exTableNote =>
      'A tabletop exercise does not measure recovery time.';

  @override
  String get exFound => 'What it revealed';

  @override
  String get exFoundMissing => 'Write what did not work';

  @override
  String get exTask => 'Open a task for what it revealed';

  @override
  String get exSave => 'Record result';

  @override
  String get exSaved => 'Exercise recorded';

  @override
  String get exSavedTask =>
      'Exercise recorded, and a task opened for what it revealed';

  @override
  String get exCannot =>
      'Exercises are recorded by people who can edit the plan, once it is approved.';

  @override
  String dutyNow(String state) {
    return 'Status now: $state';
  }

  @override
  String contNow(String state) {
    return 'Status now: $state';
  }

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get kindDuty => 'Obligation';

  @override
  String get kindRisk => 'Risk';

  @override
  String get kindApproval => 'Approval';

  @override
  String get kindContract => 'Contract';

  @override
  String get contOwnTask => 'Follow up the plans with a task';

  @override
  String get contVersion => 'Approved version';

  @override
  String get contUnwritten => 'Not written';

  @override
  String get exTaskDue => 'Task due date';

  @override
  String riskNow(String score) {
    return 'Score: $score';
  }

  @override
  String riskAmount(String why) {
    return 'Amount: $why';
  }

  @override
  String contRtoIs(String time) {
    return 'Recovery time: $time';
  }

  @override
  String get exFoundForTask => 'Write what it revealed so a task can be opened';

  @override
  String get customersListUnknown => 'Who is in this list is not known yet';

  @override
  String get payBankDocument => 'Document’s account';

  @override
  String get payBankNone => 'No account';

  @override
  String get payBankNoneHint => 'No account balance changes';

  @override
  String get payBankHidden =>
      'You cannot see this document’s account. Unless you choose another one, the payment goes to it.';

  @override
  String get mfaNoPhone => 'I don’t have my phone';

  @override
  String get mfaUseApp => 'Use the app code';

  @override
  String get mfaRecovery => 'Recovery code';

  @override
  String get mfaRecoveryHint =>
      'Enter one of the recovery codes you saved. Each code works once.';

  @override
  String get mfaRecoveryShort => 'The code has ten characters';

  @override
  String get mfaRecoveryBad =>
      'That code is wrong or has already been used. Try another one from your list.';

  @override
  String get mfaRecoverySubmit => 'Sign in with code';

  @override
  String approvalTabQueue(int n) {
    return 'For my decision $n';
  }

  @override
  String approvalTabMine(int n) {
    return 'My requests $n';
  }

  @override
  String get approvalMineEmpty =>
      'None of your requests is waiting for a decision';

  @override
  String approvalTurnAt(String who) {
    return 'Waiting for $who';
  }

  @override
  String approvalExpires(String date) {
    return 'Expires on $date if not decided';
  }

  @override
  String approvalInsteadTitle(String who) {
    return 'Approve in place of $who?';
  }

  @override
  String get approvalInsteadBody =>
      'It is not your turn. Your approval is recorded in your name for this step, and the request moves to the next one.';

  @override
  String get approvalInsteadAction => 'Approve this step';

  @override
  String approvalInsteadOf(String who) {
    return 'It is $who’s turn. Approving here takes that step.';
  }

  @override
  String get approvalWithdraw => 'Withdraw the request';

  @override
  String get approvalWithdrawNote => 'Note (optional)';

  @override
  String get approvalWithdrawn =>
      'Request withdrawn. None of it will be carried out.';

  @override
  String get approvalTakeBackStep => 'Take back my approval';

  @override
  String get approvalTakeBack => 'Take back the decision';

  @override
  String get approvalTakeBackWhy => 'Why are you taking it back?';

  @override
  String get approvalTakenBack => 'The request is waiting for a decision again';

  @override
  String approvalStepTaken(String who) {
    return 'You approved your step. Now waiting for $who.';
  }

  @override
  String get approvalStepTakenOn =>
      'You approved your step. The request is waiting for the next person.';

  @override
  String get approvalClosedWithdrawn => 'Withdrawn';

  @override
  String get approvalClosedReplaced => 'Replaced';

  @override
  String get approvalClosedExpired => 'Expired';

  @override
  String get approvalNewer => 'Open the newer request';

  @override
  String get approvalChanges => 'What will change';

  @override
  String get approvalNow => 'Now';

  @override
  String get approvalAfter => 'After';

  @override
  String approvalHiddenChanges(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more fields you cannot see',
      one: 'One more field you cannot see',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get approvalChain => 'Approvers, in order';

  @override
  String get approvalStepYou => 'You';

  @override
  String get approvalStepDone => 'Approved';

  @override
  String approvalStepBy(String who) {
    return 'Approved by $who';
  }

  @override
  String get approvalStepNow => 'Current step';

  @override
  String get approvalStepUnable =>
      'Current step, but this account cannot decide right now';

  @override
  String get approvalStepWait => 'Not reached yet';

  @override
  String get approvalStepNo => 'Rejected here';

  @override
  String approvalStepNoBy(String who) {
    return 'Rejected by $who';
  }

  @override
  String get approvalStepClosed => 'The request closed at this step';

  @override
  String get approvalHistory => 'Request history';

  @override
  String approvalHistoryAll(int n) {
    return 'Show the full history ($n)';
  }

  @override
  String get notifEscalated => 'Escalated to you';

  @override
  String get notifResolved => 'The cause of this alert is gone.';

  @override
  String notifFollowedBy(String who, String when) {
    return '$who is on it, $when.';
  }

  @override
  String get notifFollowerGone => 'an account that no longer exists';

  @override
  String get notifFollowHint =>
      'No one is on this yet. If you take it, it will not escalate above you.';

  @override
  String get notifFollow => 'I’m on it';

  @override
  String get approvalAmountHidden => 'The amount is not shown to you';

  @override
  String get approvalMasked =>
      'Some fields of this request are not shown to you';

  @override
  String get loginMustChange =>
      'You signed in with a temporary password. Change it first in Hub on the web, then sign in here with the new one.';

  @override
  String get loginMust2fa =>
      'Your account has sensitive permissions, so your organisation requires two-step verification. Turn it on in Hub on the web, then sign in here.';

  @override
  String get loginOpenWeb => 'Open Hub on the web';

  @override
  String mfaRecoveryLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You have $n recovery codes left.',
      one: 'You have one recovery code left. Create a new list in Hub on the web.',
      zero: 'That was your last recovery code. Create a new list in Hub on the web before you sign out.',
    );
    return '$_temp0';
  }

  @override
  String sessionsApp(String v) {
    return 'App $v';
  }

  @override
  String sessionsIp(String ip) {
    return 'IP $ip';
  }

  @override
  String sessionsOpened(String when) {
    return 'Opened $when';
  }

  @override
  String get sessionsWebNote =>
      'These are your phones only. Browsers signed in to your account are listed on the security page in Hub on the web.';

  @override
  String get outTitle => 'Where we are heading';

  @override
  String get outAbout =>
      'Will we make it, when cash gets tight, and what to do';

  @override
  String get outBasis => 'Figure';

  @override
  String get outReach => 'Will we make it?';

  @override
  String outYear(String label, String month) {
    return '$label, year starting $month';
  }

  @override
  String get outYearEnd => 'Expected by year end';

  @override
  String get outYearEnded => 'The year ended at';

  @override
  String outBetween(String low, String high) {
    return 'Between $low and $high';
  }

  @override
  String outTo(String low, String high) {
    return '$low to $high';
  }

  @override
  String outNoRange(int n) {
    return 'No range: $n past tries at this distance, too few to measure one';
  }

  @override
  String get outNoRangePlain => 'No range';

  @override
  String outNoForecast(String why) {
    return 'No forecast: $why';
  }

  @override
  String get outBudget => 'Budget';

  @override
  String outSoFar(String month) {
    return 'Through $month';
  }

  @override
  String get outOn => 'On budget';

  @override
  String get outBetter => 'Better than budget';

  @override
  String get outWorse => 'Worse than budget';

  @override
  String get outLeft => 'Remaining';

  @override
  String get outSpent => 'Used up before year end';

  @override
  String get outReached => 'Reached before year end';

  @override
  String outInDays(String days) {
    return 'in $days';
  }

  @override
  String get outPerMonth => 'a month';

  @override
  String outMonthly(String amount, String days) {
    return '$amount a month, $days left';
  }

  @override
  String get outParts => 'What the gap to budget is made of';

  @override
  String get outPartQty => 'From quantity';

  @override
  String outPartUnits(String n, String planned) {
    return '$n units against $planned';
  }

  @override
  String get outPartPrice => 'From average price';

  @override
  String get outPartPriceNote => 'The price itself or the product mix';

  @override
  String get outPartRest => 'From price and sales without units';

  @override
  String outPartOther(String amount) {
    return 'Includes revenue without units, such as delivery and services: $amount. It cannot be separated from price.';
  }

  @override
  String outChartSay(String label) {
    return '$label since the start of the year, month by month.';
  }

  @override
  String get outDone => 'Actual, cumulative since the start of the year';

  @override
  String get outAhead => 'Expected';

  @override
  String get outRangeKey => 'Range: covers 8 of every 10 past errors';

  @override
  String get outMonthsTable => 'Month by month';

  @override
  String get outMonth => 'Month';

  @override
  String get outActual => 'Actual';

  @override
  String get outRangeCol => 'Range';

  @override
  String get outPartial => 'Not complete';

  @override
  String get outUnknown => 'Unknown';

  @override
  String get outHow => 'How we forecast it, and past errors';

  @override
  String outTurn(int n, String off) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: 'month',
    );
    return 'In the last $_temp0 actuals were $off off the forecast, more than usual, so the range was widened.';
  }

  @override
  String outLeanMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months in a row',
      one: 'one month',
    );
    return 'Actuals beat the forecast $_temp0.';
  }

  @override
  String outLeanLess(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months in a row',
      one: 'one month',
    );
    return 'Actuals fell short of the forecast $_temp0.';
  }

  @override
  String get outSaid => 'We said';

  @override
  String get outWas => 'It was';

  @override
  String get outCash => 'When does cash get tight?';

  @override
  String get outCashUnknown => 'Cash ahead';

  @override
  String outWeeks(String day) {
    return '13 weeks after $day';
  }

  @override
  String outLowest(String day) {
    return 'Lowest point, on $day';
  }

  @override
  String get outLowestPoint => 'Lowest cash point';

  @override
  String outOpening(String day) {
    return 'Cash in the books on $day';
  }

  @override
  String get outAfterWeeks => 'After 13 weeks';

  @override
  String get outFloor => 'Floor';

  @override
  String get outUnset => 'Not set';

  @override
  String get outFloorZero => 'So we measure against zero';

  @override
  String outRecordedOnly(String why) {
    return 'Drawn from recorded items only, without future sales or their cost: $why';
  }

  @override
  String get outCashSay => 'Cash week by week so far, and day by day ahead.';

  @override
  String get outCashDone => 'Cash in the books';

  @override
  String get outRecorded => 'From recorded items only';

  @override
  String get outCashRange =>
      'Range: faster or slower collection than usual, and sales at the ends of their forecast';

  @override
  String get outCashRangeRecorded =>
      'Range: faster or slower collection than usual';

  @override
  String get outWeekTable => 'Balance week by week';

  @override
  String get outWeek => 'Week, to';

  @override
  String get outWeekLowest => 'Lowest day';

  @override
  String get outWeekEnd => 'Expected at its end';

  @override
  String get outWeekEndRecorded => 'Recorded only, at its end';

  @override
  String get outFlowTable => 'In and out each week';

  @override
  String outExpectedOf(String label) {
    return '$label (expected)';
  }

  @override
  String get outFrom => 'Where each figure comes from';

  @override
  String get outItems => 'Commitments in Hub';

  @override
  String get outItemPast => 'Past due, counted on the first day';

  @override
  String get outSame => 'Already in the books, counted from there only';

  @override
  String get outSameNote => 'Matched by amount and date, not by supplier name.';

  @override
  String get outTwice => 'Written in two places, counted once';

  @override
  String get outDo => 'What should I do?';

  @override
  String outDoShort(String amount, String day) {
    return 'Short by $amount at the lowest point, on $day';
  }

  @override
  String outDoShortNote(String later, String bills) {
    return 'Customers owe $later not expected until after the tight week, and suppliers are due $bills before or during it.';
  }

  @override
  String outDoStuck(String amount) {
    return 'Customers owe $amount we do not count on';
  }

  @override
  String get outDoStuckLate =>
      'Later than anything paid before. Open the oldest.';

  @override
  String get outDoStuckUnmeasured =>
      'Past due, with too few paid invoices to know when it will come. Open the oldest.';

  @override
  String outDoPace(String amount, String when) {
    return '$amount $when is needed to reach the budget';
  }

  @override
  String outDoPaceExpense(String amount, String when) {
    return 'Spend no more than $amount $when to stay within budget';
  }

  @override
  String outDaysLeft(String days) {
    return '$days left in the year';
  }

  @override
  String get outDoNoFloor => 'No cash floor is set';

  @override
  String get outDoNoFloorNote =>
      'The owner sets it in Hub on the web. Until then we measure against zero.';

  @override
  String get outDoGaps => 'Commitments with no known amount';

  @override
  String get outDoGapsNote =>
      'Listed under the cash chart. Complete them in their records to count them.';

  @override
  String get outDoNoBudget => 'No approved budget for this figure';

  @override
  String get outDoNoBudgetNote =>
      'Without a budget we know where we are heading, not whether we make it. Write one in Hub on the web.';

  @override
  String get outTry => 'Try: what if?';

  @override
  String get outTryNote =>
      'A calculation only. Nothing changes in Hub or Odoo.';

  @override
  String get outLeverSales => 'Sales quantity (%)';

  @override
  String get outLeverPrice => 'Price (%)';

  @override
  String get outLeverDelay => 'Collection delay (days)';

  @override
  String outLeverExpense(String currency) {
    return 'New expense ($currency)';
  }

  @override
  String get outLeverOnce => 'Once, not every month';

  @override
  String get outTryGo => 'Calculate';

  @override
  String get outTryBack => 'Back to actual';

  @override
  String outTryFailed(String why) {
    return 'Not calculated: $why';
  }

  @override
  String outIf(String words) {
    return 'If: $words';
  }

  @override
  String get outNow => 'Now';

  @override
  String get outThen => 'After';

  @override
  String outYearEndOf(String label) {
    return '$label at year end';
  }

  @override
  String get outFall => 'Falls below the floor';

  @override
  String outFallWeek(int n) {
    return 'Week $n';
  }

  @override
  String outFallMay(int n) {
    return 'Might, in week $n';
  }

  @override
  String get outFallNone => 'It does not';

  @override
  String get outOwnCash => 'Follow up on cash with a task';

  @override
  String get outOwnBudget => 'Follow up on the budget with a task';

  @override
  String get outProposedCash =>
      'Proposed by the cash watch when it expected cash to fall below the floor. It is not created until you approve it.';

  @override
  String get outProposedBudget =>
      'Proposed by the budget watch when spending passed or was expected to pass the budget. It is not created until you approve it.';

  @override
  String get outRejected =>
      'Proposal rejected. It will not return for the same case.';

  @override
  String outAsOf(String day) {
    return 'Last complete day $day. Anything after it is a forecast, not a measurement.';
  }

  @override
  String outBooksAsOf(String day) {
    return 'Books through $day.';
  }

  @override
  String get repTitle => 'Report centre';

  @override
  String get repAbout => 'Company figures, each with its question and chart';

  @override
  String get repOne => 'Report';

  @override
  String get repAsk => 'Ask in your words: who has not paid us?';

  @override
  String get repClear => 'Clear search';

  @override
  String get repSaved => 'My saved reports';

  @override
  String get repReceived => 'Sent to me by colleagues';

  @override
  String repFrom(String who) {
    return 'From $who';
  }

  @override
  String get repNone => 'No reports are open to your account.';

  @override
  String get repNoMatch => 'No report answers this. Try other words.';

  @override
  String get repClosest => 'Closest to your question';

  @override
  String get repOther => 'Other reports';

  @override
  String get repOnWeb => 'Opens on the web';

  @override
  String get repShut => 'No longer open to your account';

  @override
  String repSends(String when) {
    return 'Sent $when';
  }

  @override
  String get repPaused => 'Sending is paused';

  @override
  String get repLastFailed => 'The last send failed';

  @override
  String get repWaiting => 'Waiting for its source, then it will be sent';

  @override
  String get repOwnerLost =>
      'Sending stopped: it is no longer open to its owner';

  @override
  String repBadPeriod(String why) {
    return 'Could not read the period: $why. Showing the month through yesterday.';
  }

  @override
  String get repDetail => 'Details';

  @override
  String get repEmpty =>
      'No rows for these choices. The source was read and is empty.';

  @override
  String repSource(String name) {
    return 'Source: $name, imported read-only. Never added to Hub records.';
  }

  @override
  String get repSaveOnWeb =>
      'Save, schedule or download as CSV in Hub on the web.';

  @override
  String get repOpen => 'Open its screen';

  @override
  String get repOpenWeb => 'Open its screen on the web';

  @override
  String get repMonth => 'This month through yesterday';

  @override
  String get repLastMonth => 'All of last month';

  @override
  String get repDays30 => 'Last 30 days';

  @override
  String get repQuarter => 'This quarter through yesterday';

  @override
  String get repYear => 'This year through yesterday';

  @override
  String get repCustom => 'A period I choose';

  @override
  String get repPrevious => 'Previous period';

  @override
  String get repLastYear => 'Same period last year';

  @override
  String get repBy => 'By';

  @override
  String get repByProduct => 'Product';

  @override
  String get repByChannel => 'Channel';

  @override
  String get repByCustomer => 'Customer';

  @override
  String get repState => 'State';

  @override
  String get repNeeds => 'Needs a decision';

  @override
  String get repOut => 'Out of stock';

  @override
  String get repShort => 'Runs out before supply arrives';

  @override
  String get repReorder => 'Time to reorder';

  @override
  String get repEnough => 'Enough';

  @override
  String get repIdle => 'No recent sales';

  @override
  String get repStateUnknown => 'Unknown';

  @override
  String get repAll => 'All items';

  @override
  String repNoCompare(String why) {
    return 'No comparison: $why';
  }

  @override
  String get repUp => 'Up';

  @override
  String get repDown => 'Down';

  @override
  String get repFlat => 'No change';

  @override
  String repWas(String amount) {
    return 'was $amount';
  }

  @override
  String get repIncomplete =>
      'The source for this period has not fully arrived, so do not treat the figure as final.';

  @override
  String repTotal(String amount) {
    return 'Total $amount.';
  }

  @override
  String repIn(String currency) {
    return 'Amounts in $currency.';
  }

  @override
  String get repUnknown => 'Unknown';

  @override
  String get repParts => 'The parts as a table';

  @override
  String get repCameFrom => 'Where it came from';

  @override
  String get repWentTo => 'Where it went';

  @override
  String repMain(String column) {
    return 'The figure beside each row: $column';
  }

  @override
  String get repSavedFailed =>
      'Could not read your saved reports now. Pull to refresh.';

  @override
  String get wfDraftWait => 'Waiting for approval. Not in force until then.';

  @override
  String get wfApprove => 'Approve the terms';

  @override
  String wfApproveAsk(int n) {
    return 'Approve version $n?';
  }

  @override
  String wfApproveBody(String name) {
    return '“$name” works under them from now on, in place of the earlier ones.';
  }

  @override
  String get wfApproved => 'Terms approved';

  @override
  String get wfRefuse => 'Reject the terms';

  @override
  String get wfRefuseWhy => 'Why you reject it';

  @override
  String get wfRefuseDo => 'Reject';

  @override
  String get wfRefused => 'Terms rejected';

  @override
  String get wfTermsWho => 'Responsible person';

  @override
  String get wfGive => 'Give it work';

  @override
  String get wfGiveDo => 'Assign';

  @override
  String get wfGiven => 'Work assigned';

  @override
  String get wfGiveTitle => 'What is needed';

  @override
  String get wfGiveWhat => 'Details';

  @override
  String get wfGiveDue => 'Due date';

  @override
  String get wfGiveProject => 'Project';

  @override
  String get wfGiveProjectMaybe => 'Project, if any';

  @override
  String get wfGiveNoProjects =>
      'You see no project in its company, and assigning needs one.';

  @override
  String get wfHand => 'Give it to a digital worker';

  @override
  String get wfTake => 'Take it back';

  @override
  String get wfTakeAsk => 'Take the task back from the digital worker?';

  @override
  String get wfTakeBody =>
      'The task goes back to having no assignee, and its open round ends.';

  @override
  String get wfTaken => 'Task taken back';

  @override
  String get wfAgain => 'Run it again';

  @override
  String get wfAgainDone => 'Back in the queue';

  @override
  String get wfDigitalHidden =>
      'This task\'s assignee is hidden from your role, so who works on it is not shown.';

  @override
  String get wfFollowAsk => 'Open a task for this follow-up?';

  @override
  String get wfFollowDo => 'Open the task';

  @override
  String get wfFollowDone => 'Task opened in your name';

  @override
  String get wfFollowNo => 'Reject the follow-up';

  @override
  String get wfFollowNoDone => 'Follow-up rejected';

  @override
  String get kpiRuleFirst => 'Its rule has not changed since it was built';

  @override
  String kpiRule(int n, String day) {
    return 'Rule $n, since $day';
  }

  @override
  String kpiSourceShut(String name) {
    return 'Source: $name, not open to your account';
  }

  @override
  String planEndedWhy(String why) {
    return 'Why: $why';
  }

  @override
  String get planDecisionGone =>
      'The decision recorded for this review was deleted.';

  @override
  String get planDecisionHidden =>
      'This review has a decision that is hidden from your account.';

  @override
  String get planDecisionNone => 'No decision was recorded for this review.';

  @override
  String get planVersions => 'Plan versions';

  @override
  String get planVersionDraft => 'Read on this page until it is approved.';

  @override
  String planBecause(String why) {
    return 'Because: $why';
  }

  @override
  String planCancelledWhy(String why) {
    return 'Cancelled: $why';
  }

  @override
  String planDecidedOn(String day) {
    return 'Approved $day';
  }

  @override
  String planChangedFrom(int n) {
    return 'What changed from version $n';
  }

  @override
  String get planTradeOff => 'What we give up for it';

  @override
  String get planDifference => 'What changed';

  @override
  String planBetween(int a, int b) {
    return 'From version $a to version $b';
  }

  @override
  String get planWhyChanged => 'Why it changed';

  @override
  String get planEased => 'What became easier';

  @override
  String get planEveryChange => 'Every change';

  @override
  String get planSame => 'No difference in what you can see.';

  @override
  String planWasValue(String v) {
    return 'Was: $v';
  }

  @override
  String planNowValue(String v) {
    return 'Now: $v';
  }

  @override
  String get dutyOwnerHidden => 'Owner: hidden from you';

  @override
  String get dutyOwnerNone => 'No owner';

  @override
  String get dutyTabProcedures => 'Procedures';

  @override
  String get dutyWebCalendar =>
      'Writing and approving procedures, and the calendar, are in Hub on the web.';

  @override
  String get dutyWeekUnsure =>
      'Nothing you can see is late, but some dates are hidden from you and may be late.';

  @override
  String dutyAskOther(String act) {
    return 'Needed from whoever is allowed: $act';
  }

  @override
  String get riskUnproven => 'Closed without standing evidence';

  @override
  String get riskUnprovenNote =>
      'Nothing proves they are gone. Attach evidence or reopen them.';

  @override
  String get riskScoreHidden => 'Score hidden from you';

  @override
  String get riskClosed => 'Closed risk';

  @override
  String shownOf(int n, int total) {
    return 'Showing $n of $total.';
  }

  @override
  String get procNone => 'No written procedures for this company.';

  @override
  String procApproved(String day) {
    return 'Approved $day';
  }

  @override
  String get procWaiting => 'A version awaits approval';

  @override
  String get procDraft => 'Unsent draft';

  @override
  String get procAck => 'Staff confirm reading it';

  @override
  String get procUnapproved => 'No approved version';

  @override
  String get procClaimed => 'Marked in force, but no version was approved.';

  @override
  String get proofLink => 'Link a record as evidence';

  @override
  String get proofLinkFrom => 'From which records';

  @override
  String get proofLinkMissing => 'Choose the record first';

  @override
  String get proofLinkDates =>
      'A record is judged by its own date. Enter a date here only if it has none.';

  @override
  String get proofSeen => 'Its date';

  @override
  String get proofLinkSend => 'Link record';

  @override
  String get proofLinked => 'Record linked as evidence';

  @override
  String get proofOpenFile => 'Open file';

  @override
  String get proofWithdraw => 'Withdraw evidence';

  @override
  String get proofWithdrawFile =>
      'The file stays attached to the record but no longer counts as evidence.';

  @override
  String get proofWithdrawBody =>
      'The linked record stays as it is but no longer counts as evidence.';

  @override
  String get proofWithdrawn => 'Evidence withdrawn';

  @override
  String get contDepHidden => 'Recovery time hidden from you';

  @override
  String get payBankMasked =>
      'This document’s account is hidden from you. If it has one, the payment goes to it unless you choose another.';

  @override
  String get payBankMaybe => 'Document’s account, if any';

  @override
  String get notifOnWeb => 'This screen is in Hub on the web.';

  @override
  String get notifChannels => 'Where each type reaches you';

  @override
  String get notifChannelsHint =>
      'The bell in Hub gets everything. These are extra channels.';

  @override
  String notifLocked(String names) {
    return '$names: cannot be turned off for this type.';
  }

  @override
  String notifQuiet(String from, String to) {
    return 'Quiet hours from $from to $to, company time: pushes wait until they end; urgent ones arrive at once.';
  }

  @override
  String get readsTitle => 'Who read this record';

  @override
  String readsSince(String day) {
    return 'Recording started $day.';
  }

  @override
  String readsStopped(String day) {
    return 'It stopped $day.';
  }

  @override
  String get readsOff => 'Recording is off now.';

  @override
  String readsKeep(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Kept for $n days.',
      one: 'Kept for one day.',
    );
    return '$_temp0';
  }

  @override
  String get readsNone => 'No reading was recorded before yours.';

  @override
  String get readsGone => 'Deleted account';

  @override
  String readsSaw(String names) {
    return 'Saw: $names';
  }

  @override
  String get readsMore =>
      'These are the latest reads. Older ones are in Hub on the web.';

  @override
  String get recordKept => 'Left as it was';

  @override
  String get recordKeptHint =>
      'The version was restored, except for these fields.';

  @override
  String get recordKeptAll =>
      'Nothing changed: these fields are not restored from the version.';

  @override
  String get approvalMineFailed => 'Could not load “My requests”.';

  @override
  String get listJoin => ', ';

  @override
  String get approvalTakeBackMin => 'At least three characters';

  @override
  String get errIncomplete =>
      'The server reply arrived incomplete, so nothing from it is shown.';

  @override
  String get srcTitle => 'Sources and matching';

  @override
  String get srcAbout => 'Whether the import is complete and matches Odoo';

  @override
  String get srcNone => 'No linked source to report on.';

  @override
  String srcSince(String day) {
    return 'Data from $day';
  }

  @override
  String get srcNow => 'Now';

  @override
  String get srcMonths => 'Month by month';

  @override
  String get srcNotCompared => 'Not compared with Odoo yet.';

  @override
  String srcDiffers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comparisons do not match',
      one: '1 comparison does not match',
    );
    return '$_temp0';
  }

  @override
  String srcMoved(int n) {
    return '$n changed while comparing';
  }

  @override
  String srcFailed(int n) {
    return '$n could not be compared';
  }

  @override
  String srcAgrees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n match',
      one: '1 matches',
    );
    return '$_temp0';
  }

  @override
  String srcAt(String at) {
    return 'Compared $at';
  }

  @override
  String get srcFigure => 'Figure';

  @override
  String get srcTheirs => 'In Odoo';

  @override
  String get srcOurs => 'Here';

  @override
  String get srcDiff => 'Difference';

  @override
  String get rateTitle => 'Exchange rates';

  @override
  String get rateAbout =>
      'The last recorded rate for each currency and who published it';

  @override
  String rateOn(String day) {
    return 'Rate of $day';
  }

  @override
  String get rateNone => 'No rate recorded up to this day.';

  @override
  String get rateWhere => 'Rates are entered in Hub on the web.';

  @override
  String rateSays(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get rateNoSource => 'Publisher not recorded';

  @override
  String get rateInverted => 'Worked out from the reverse rate';

  @override
  String get rateOld =>
      'More than 31 days old, so sales and books are not converted with it.';

  @override
  String get closeTitle => 'Closing periods';

  @override
  String get closeAbout =>
      'How far the books are closed, who asked and who approved';

  @override
  String get closeOpen => 'No period is closed';

  @override
  String closeThrough(String day) {
    return 'The books are closed through $day';
  }

  @override
  String get closeMeans =>
      'Nothing dated in a closed period can be added, changed or deleted.';

  @override
  String get closeAsk => 'Ask to close';

  @override
  String get closeDay => 'Last day to close';

  @override
  String closeAskThrough(String day) {
    return 'Close the books through $day';
  }

  @override
  String get closeNote => 'Note (optional)';

  @override
  String get closeAsked => 'Request sent. Someone else approves it.';

  @override
  String get closeWaiting => 'A request awaiting a decision';

  @override
  String get closeEntries => 'Entries in this period';

  @override
  String get closeDocuments => 'Documents in this period';

  @override
  String closeBlocked(int entries, int documents) {
    return 'Drafts in the period prevent closing. Entries: $entries, documents: $documents.';
  }

  @override
  String get closeApprove => 'Approve closing';

  @override
  String closeApproveThrough(String day) {
    return 'Close the books through $day?';
  }

  @override
  String get closeApproved => 'Period closed.';

  @override
  String get closeRefuse => 'Refuse the request';

  @override
  String get closeRefused => 'Request refused.';

  @override
  String get closeWithdraw => 'Withdraw my request';

  @override
  String get closeWithdrawn => 'Request withdrawn.';

  @override
  String get closeReopen => 'Reopen the period';

  @override
  String closeReopenThrough(String day) {
    return 'Reopen what was closed through $day';
  }

  @override
  String get closeReopened => 'Period reopened.';

  @override
  String get closeHistory => 'Earlier';

  @override
  String get closeBy => 'Requested';

  @override
  String get closeDecided => 'Decided';

  @override
  String get closeOpened => 'Reopened';

  @override
  String get kindTitle => 'Account kinds';

  @override
  String get kindAbout =>
      'The kind of each expense and income account, and what is not classified yet';

  @override
  String get kindNoList => 'Account kinds are not available now';

  @override
  String get kindAllDone => 'Every account is classified';

  @override
  String kindWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n accounts await a kind',
      one: '1 account awaits a kind',
    );
    return '$_temp0';
  }

  @override
  String kindPeriod(String from, String to) {
    return 'Amounts from $from to $to';
  }

  @override
  String get kindReadOnly => 'Those who edit entries classify them.';

  @override
  String get kindEmpty => 'No account moved in this period.';

  @override
  String get kindNone => 'Not classified';

  @override
  String get kindStated => 'From the account type in Odoo';

  @override
  String kindMaybe(String kind, String why) {
    return 'Possibly: $kind. $why';
  }

  @override
  String kindSuggested(String kind) {
    return '$kind (suggested)';
  }

  @override
  String get kindSave => 'Save the kind';

  @override
  String get kindSaved => 'Kind saved.';

  @override
  String get chgTitle => 'What changed';

  @override
  String get chgAbout =>
      'Changes in the company worth a look, with their figures';

  @override
  String get chgOne => 'The note in detail';

  @override
  String get chgNothing => 'Checked, nothing worth noting.';

  @override
  String get chgNotJudged => 'Not judged yet.';

  @override
  String get chgOwnTask => 'A review task';

  @override
  String get chgProposed =>
      'Suggested from what was noted. No task is opened until you approve it.';

  @override
  String get chgRejected => 'Suggestion rejected.';

  @override
  String get chgPlan => 'Plan and budget';

  @override
  String chgLimit(String amount) {
    return 'A payment is large from $amount. The owner sets the limit on the web.';
  }

  @override
  String chgHidden(String what) {
    return 'Hidden from you: $what';
  }

  @override
  String chgAgainst(String span) {
    return 'Against: $span';
  }

  @override
  String chgSince(String day) {
    return 'Flagged $day';
  }

  @override
  String chgSeenBy(String who, String day) {
    return '$who has followed it since $day';
  }

  @override
  String get chgOpen => 'Open what is behind it';

  @override
  String get chgGone => 'This note is gone: the rule no longer applies.';

  @override
  String get chgRule => 'The rule';

  @override
  String get chgBehind => 'The lines behind it';

  @override
  String chgPrice(String price) {
    return 'Unit price $price';
  }

  @override
  String get auditTitle => 'Books audit';

  @override
  String get auditAbout =>
      'What does not agree in the imported record, and the decision on it';

  @override
  String get auditPartyHidden => 'The party is hidden from you';

  @override
  String get auditNoNames => 'Party names are hidden from you.';

  @override
  String auditOnly(String check) {
    return 'One check: $check';
  }

  @override
  String get auditNone => 'Everything was checked, and nothing waits.';

  @override
  String get auditNoneSome =>
      'Nothing waits in what was checked. What was not checked is listed below.';

  @override
  String get auditNoneHere => 'Nothing here.';

  @override
  String get auditPending => 'The checks have not finished yet.';

  @override
  String get auditChecks => 'The checks';

  @override
  String auditHidden(String what) {
    return 'Checks hidden from you with the bank balance: $what';
  }

  @override
  String get auditFound => 'Has findings';

  @override
  String get auditClean => 'Clean';

  @override
  String get auditNotChecked => 'Not checked';

  @override
  String get auditWaits => 'Awaiting the check';

  @override
  String get auditCheckMore => 'The rule and its years';

  @override
  String get auditUnsure => 'A sign, not a verdict: it may be correct.';

  @override
  String auditYearFound(int found, int of) {
    return '$found of $of have a finding';
  }

  @override
  String auditYearClean(int of) {
    return '$of checked, no finding';
  }

  @override
  String get auditShow => 'Show what waits from it';

  @override
  String get auditOne => 'The finding';

  @override
  String get auditReference => 'Reference';

  @override
  String get auditDay => 'Date';

  @override
  String get auditParty => 'Party';

  @override
  String auditGone(String day) {
    return 'Gone on $day: no longer in the record.';
  }

  @override
  String get auditDecision => 'The decision';

  @override
  String get auditUndecided => 'Nothing has been said about it yet';

  @override
  String get auditAccept => 'Accept it as it is';

  @override
  String get auditAgain => 'Put it back to waiting';

  @override
  String get auditSaved => 'Decision saved.';

  @override
  String get auditNoLonger =>
      'The record changed after this decision, so the finding waits again.';

  @override
  String get auditDo => 'What to do';

  @override
  String get auditRule => 'How it was found';

  @override
  String get auditLines => 'The account lines';

  @override
  String auditDocument(String name) {
    return 'Document $name';
  }

  @override
  String get auditWithheld => 'Part of the document is hidden from you.';

  @override
  String get auditItems => 'Lines';

  @override
  String auditQuantity(String n) {
    return 'Quantity $n';
  }

  @override
  String get auditEntry => 'The entry';

  @override
  String get auditAccount => 'Account';

  @override
  String get auditDebit => 'Debit';

  @override
  String get auditCredit => 'Credit';

  @override
  String get lawTitle => 'Legal file';

  @override
  String get lawAboutAll =>
      'Entities and who owns them, and dates of cases, licences and letters';

  @override
  String lawWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proposed links await verification.',
      one: '1 proposed link awaits verification.',
    );
    return '$_temp0';
  }

  @override
  String get lawNear => 'What is coming up';

  @override
  String get lawNearNone => 'Nothing is due soon.';

  @override
  String get lawNearHidden => 'Dates are hidden from you.';

  @override
  String lawNearWithout(String what) {
    return 'Dates you cannot read are not included: $what';
  }

  @override
  String get lawDatesOnly =>
      'You see the dates only. Entity files are hidden from you.';

  @override
  String lawOn(String day) {
    return 'Due $day';
  }

  @override
  String lawWas(String day) {
    return 'Was due $day';
  }

  @override
  String get lawEntities => 'Entities';

  @override
  String get lawEntitiesNone => 'No entity written yet.';

  @override
  String lawCompanyState(String company, String state) {
    return '$company: $state';
  }

  @override
  String get lawCompanyHidden => 'A company hidden from you';

  @override
  String get lawStart => 'Start an entity file';

  @override
  String get lawWithout => 'Companies without an entity yet';

  @override
  String get lawEntity => 'Entity';

  @override
  String get lawAsNow => 'As it is today';

  @override
  String lawAsWas(String day) {
    return 'As it was on $day';
  }

  @override
  String get lawPastNote =>
      'Reading a past day. Dates, cases and links are today\'s state, so they are not shown.';

  @override
  String get lawToNow => 'Back to today';

  @override
  String get lawLater => 'Starts later';

  @override
  String lawFrom(String day) {
    return 'From $day';
  }

  @override
  String lawUntil(String day) {
    return 'Until $day';
  }

  @override
  String lawSource(String title) {
    return 'Source: $title';
  }

  @override
  String get lawSourceHidden => 'Its source is hidden from you';

  @override
  String get lawUnsourced => 'No source written';

  @override
  String get lawOpenSource => 'Open the source';

  @override
  String get lawIdentity => 'Identity';

  @override
  String get lawDifferences => 'Differs from the company page';

  @override
  String get lawDifferencesNote => 'Correct whichever was written wrong.';

  @override
  String get lawHere => 'In the file';

  @override
  String get lawThere => 'On the company page';

  @override
  String get lawNotWritten => 'Not written';

  @override
  String get lawAdd => 'Add to the file';

  @override
  String get lawFact => 'A fact in the file';

  @override
  String get lawGaps => 'What the file lacks';

  @override
  String get lawWriteIt => 'Write it';

  @override
  String get lawHasNone => 'It has none';

  @override
  String get lawNotes => 'Notes';

  @override
  String get lawAccess => 'Who opens the file';

  @override
  String get lawLog => 'File log';

  @override
  String get lawLogNone => 'Nothing written yet.';

  @override
  String get lawDiscard => 'Delete the draft';

  @override
  String lawDiscardBody(String name) {
    return 'The draft “$name” is deleted for good.';
  }

  @override
  String lawProposal(String company) {
    return 'Link awaiting verification: $company';
  }

  @override
  String lawProposedBy(String who) {
    return 'Proposed by $who';
  }

  @override
  String get lawUnknownEntity =>
      'It is not known who wrote the entity\'s identity as it is now.';

  @override
  String get lawUnknownCompany =>
      'It is not known who wrote the company\'s identity as it is now.';

  @override
  String get lawVerifyLink => 'Verified, they are the same';

  @override
  String get lawRefuseLink => 'They are not the same';

  @override
  String get lawOwners => 'Ownership';

  @override
  String get lawPrivate => 'Ownership and private facts are hidden from you.';

  @override
  String get lawShares => 'Shares';

  @override
  String lawSharesLeft(String left) {
    return 'No owner written for $left';
  }

  @override
  String get lawOpenFile => 'Open its file';

  @override
  String lawClosed(int n) {
    return '$n closed';
  }

  @override
  String get lawNone => 'None.';

  @override
  String get lawCompanies => 'Linked companies';

  @override
  String get lawCompaniesNone => 'No company is linked yet.';

  @override
  String lawCompaniesHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more companies are hidden from you',
      one: '1 more company is hidden from you',
    );
    return '$_temp0';
  }

  @override
  String get lawLink => 'Propose linking a company';

  @override
  String get lawLinkBasis => 'What it is based on (optional)';

  @override
  String get lawLinkAsk => 'Propose';

  @override
  String get lawUnlink => 'End the link';

  @override
  String get lawRegistrations => 'Licences and registrations';

  @override
  String get lawCases => 'Cases';

  @override
  String get lawLetters => 'Letters';

  @override
  String get lawActs => 'Minutes';

  @override
  String get lawCompany => 'Company file';

  @override
  String get lawCompanyWaiting =>
      'A link to an entity is proposed and not verified yet.';

  @override
  String get lawCompanyNone => 'No legal entity is written for it.';

  @override
  String get lawFactsNone => 'Nothing written in its file yet.';

  @override
  String lawUnknown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n things we do not know about it',
      one: '1 thing we do not know about it',
    );
    return '$_temp0';
  }

  @override
  String get lawLate => 'A date has passed';

  @override
  String lawVerifiedBy(String who) {
    return 'Verified by $who';
  }

  @override
  String lawClosedBy(String who) {
    return 'Ended by $who';
  }

  @override
  String get lawGive => 'Give access';

  @override
  String get lawGiveNobody => 'Nobody can be given access now.';

  @override
  String get lawGiveTo => 'To whom';

  @override
  String get lawGiveWhy => 'Why it is needed';

  @override
  String get lawGiveWhyMin => 'At least ten characters';

  @override
  String get lawGiveUntil => 'Ends on';

  @override
  String get lawGiveUntilHint => 'Without a day it stays until withdrawn.';

  @override
  String get lawGiveReads => 'Reads the file. Choose what more:';

  @override
  String get lawGrants => 'Given access';

  @override
  String get lawGrantsNone => 'Nobody was given access.';

  @override
  String get lawThrough => 'Opens it by role';

  @override
  String get lawThroughNote =>
      'Not withdrawn here: their roles read these companies\' files.';

  @override
  String get lawTake => 'Withdraw access';

  @override
  String lawTakeFrom(String who) {
    return 'Withdraw access from $who';
  }

  @override
  String get lawGrantOn => 'Standing';

  @override
  String get lawGrantLater => 'Starts later';

  @override
  String get lawGrantEnded => 'Ended';

  @override
  String get lawGrantTaken => 'Withdrawn';

  @override
  String get lawReads => 'Reads';

  @override
  String lawGivenBy(String who) {
    return 'Given by $who';
  }

  @override
  String lawTakenBy(String who) {
    return 'Withdrawn by $who';
  }

  @override
  String lawForCompany(String company) {
    return 'It will be proposed for $company, and someone else verifies it.';
  }

  @override
  String get lawHow => 'What happened';

  @override
  String get lawHowChanged => 'It changed';

  @override
  String get lawHowWrong => 'It was wrong';

  @override
  String get lawHowFrom => 'Changed from';

  @override
  String get lawHowWhy => 'What you are correcting';

  @override
  String get lawChoose => 'Choose';

  @override
  String lawRequired(String field) {
    return '$field (required)';
  }

  @override
  String get lawFromDay => 'From';

  @override
  String get lawFromHint =>
      'If you do not know when it began, write the first day you know it was true.';

  @override
  String get lawFromChange => 'The current one ends the night before.';

  @override
  String get lawToDay => 'Until';

  @override
  String get lawToHint => 'Without a day: still standing.';

  @override
  String get lawLastDay => 'Its last day';

  @override
  String get lawSourceField => 'Source';

  @override
  String get lawSourceNote => 'Where in the source, or how it is known';

  @override
  String get lawWantsPaper => 'This one is written from its paper.';

  @override
  String lawWroteBy(String who) {
    return 'Written by $who';
  }

  @override
  String get lawTwinTitle => 'One like it is written';

  @override
  String get lawTwinGo => 'Write it anyway';

  @override
  String get lawPaid => 'Paid';

  @override
  String get lawOwed => 'Not paid';

  @override
  String lawPart(String left) {
    return 'Partly paid, $left left';
  }

  @override
  String get lawWord => 'Written without a document';

  @override
  String get lawUnseen => 'Its document is hidden from you';

  @override
  String get lawVoid => 'Not counted';

  @override
  String get lawStateUnknown => 'State unknown';

  @override
  String lawPaperNo(String no) {
    return 'Document $no';
  }

  @override
  String get lawOpenPaper => 'Open the document';

  @override
  String get lawAbout => 'About the case';

  @override
  String get lawContested => 'Contested by';

  @override
  String get lawAboutUnknown =>
      'It is not written which case this objection or appeal is on.';

  @override
  String get lawCosts => 'Costs';

  @override
  String get lawCostsHidden => 'The case amounts are hidden from you.';

  @override
  String get lawCostsNone => 'No cost written yet.';

  @override
  String lawPaidIn(String currency) {
    return 'Paid in $currency';
  }

  @override
  String lawOwedNote(String amount) {
    return 'Not paid: $amount';
  }

  @override
  String lawCostsUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines have hidden documents and are not in the total.',
      one: '1 line has a hidden document and is not in the total.',
    );
    return '$_temp0';
  }

  @override
  String lawCostsVoid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines are not counted.',
      one: '1 line is not counted.',
    );
    return '$_temp0';
  }

  @override
  String get lawCostAdd => 'Add a cost';

  @override
  String get lawCostRemove => 'Remove from costs';

  @override
  String get lawCostPaper => 'Its document arrived';

  @override
  String get lawCostKind => 'Cost kind';

  @override
  String get lawCostDenied => 'Those who edit the case write its costs.';

  @override
  String get lawNoPapers => 'No financial document to choose now.';

  @override
  String get lawByPaper => 'From a document';

  @override
  String get lawByWord => 'Without a document';

  @override
  String get lawPaper => 'Financial document';

  @override
  String get lawAmount => 'Amount';

  @override
  String lawAmountIn(String currency) {
    return 'Amount in $currency';
  }

  @override
  String get lawCurrency => 'Currency';

  @override
  String get lawPaidOn => 'Paid on';

  @override
  String get lawActHead => 'Approval of the minutes';

  @override
  String get lawActHidden => 'The state of these minutes is hidden from you.';

  @override
  String get lawActDraft => 'A draft, not approved';

  @override
  String get lawActApproved => 'Approved';

  @override
  String get lawActCancelled => 'Cancelled';

  @override
  String get lawActRefused => 'The last request was refused';

  @override
  String get lawActBlind =>
      'Part of the minutes is hidden from you, so you cannot approve them and what they lack is not listed.';

  @override
  String get lawActLacks => 'It lacks';

  @override
  String get lawActPaper => 'The signed paper';

  @override
  String lawApprovedBy(String who) {
    return 'Approved by $who';
  }

  @override
  String lawCancelledBy(String who) {
    return 'Cancelled by $who';
  }

  @override
  String lawRefusedBy(String who) {
    return '$who refused the request';
  }

  @override
  String get lawWaitsApprove => 'Approval was requested';

  @override
  String get lawWaitsCancel => 'Cancellation was requested';

  @override
  String lawAskedBy(String who) {
    return 'Requested by $who';
  }

  @override
  String get lawWaitsStale =>
      'The minutes changed after the request, so it cannot be decided. Request again.';

  @override
  String get lawApprove => 'Approve the minutes';

  @override
  String get lawApproveCancel => 'Approve the cancellation';

  @override
  String get lawAsk => 'Request approval';

  @override
  String get lawAskCancel => 'Request cancellation';

  @override
  String get lawRests => 'It cannot be cancelled while these rest on it';

  @override
  String lawActWrites(String what) {
    return 'Write in the entity file: $what';
  }

  @override
  String get lawDividend => 'Dividends';

  @override
  String get lawDividendHidden => 'The dividends are hidden from you.';

  @override
  String get lawDivTotal => 'Distributed';

  @override
  String get lawDivLeft => 'Left';

  @override
  String get lawDivOver => 'Over the share';

  @override
  String get lawDivDue => 'Share due';

  @override
  String get lawDivLoose => 'Paid, recipient unknown';

  @override
  String get lawDivLooseNote =>
      'No payment can be written until its owner is stated.';

  @override
  String lawDivUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments have hidden documents, so what is left is not known.',
      one: '1 payment has a hidden document, so what is left is not known.',
    );
    return '$_temp0';
  }

  @override
  String get lawPayments => 'Payments';

  @override
  String get lawPay => 'Write a payment';

  @override
  String get lawPayDenied => 'No payment can be written on these minutes now.';

  @override
  String get lawPayTo => 'Owner';

  @override
  String get lawPayRef => 'Transfer or cheque number (required)';

  @override
  String lawPayRefIs(String ref) {
    return 'Transfer $ref';
  }

  @override
  String get lawPayUnknown => 'Recipient unknown';

  @override
  String get lawPayLoose =>
      'Not known which owner on the decision day it is for.';

  @override
  String get lawPayNotOwner =>
      'It is for none of the owners on the decision day.';

  @override
  String get lawPayByName =>
      'Follows the owner by name only: the share changed later and no identity number proves it.';

  @override
  String lawSaidBy(String who) {
    return '$who said whose it is';
  }

  @override
  String get lawSaidSome => 'It was said whose it is';

  @override
  String lawLeft(String amount) {
    return '$amount left';
  }

  @override
  String get lawUnpay => 'Remove the payment';

  @override
  String get lawWhose => 'Whose payment is this';

  @override
  String get lawWhoseNone => 'None of them';

  @override
  String get lawWhoseWhy => 'How it is known';

  @override
  String get lawReply => 'The reply';

  @override
  String get lawLetterHidden => 'The state of this letter is hidden from you.';

  @override
  String lawReplyLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get lawMoreReplies => 'Other replies';

  @override
  String get lawDrafts => 'Replies not sent';

  @override
  String get lawLetterAbout => 'In reply to';

  @override
  String get lawReplyWaits => 'It awaits a reply recorded as sent.';

  @override
  String get lawReplyWrite => 'Write the reply';

  @override
  String get lawPrivilege => 'Legal privilege';

  @override
  String get lawPrivileged => 'Privileged';

  @override
  String get lawPrivilegeOff => 'Not privileged';

  @override
  String get lawPrivilegedMeans => 'Only those with its permission know of it.';

  @override
  String get lawWithDocument =>
      'Its privilege comes from its document, and is lifted there.';

  @override
  String get lawMark => 'Mark as privileged';

  @override
  String get lawMarkWhy => 'What it is about, and with which lawyer';

  @override
  String get lawMarkNote => 'After this only those with its permission see it.';

  @override
  String get lawMarkCase => 'About which case';

  @override
  String get lawMarkNoCase => 'Not about a case';

  @override
  String get lawLift => 'Lift the privilege';

  @override
  String get lawLiftNote => 'After this everyone who sees its record sees it.';

  @override
  String get lawSame => 'The same file elsewhere';

  @override
  String get lawSameNote =>
      'Not privileged there: whoever reaches it opens it.';

  @override
  String lawSameUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more places are hidden from you',
      one: '1 more place is hidden from you',
    );
    return '$_temp0';
  }

  @override
  String lawPanelFailed(String why) {
    return 'Could not refresh the legal file. $why';
  }

  @override
  String get pickSearch => 'Search';

  @override
  String get pickNone => 'No result.';

  @override
  String get errStepUpDeclined =>
      'Your identity was not confirmed, so nothing was done.';

  @override
  String get lawDiffers => 'Different';

  @override
  String get lawGiveFromHint => 'Without a day: it starts today.';

  @override
  String lawSomeOf(int n, int total) {
    return 'Showing $n of $total';
  }

  @override
  String get closeNothingLeft =>
      'Closed through yesterday, so there is no day to close now.';

  @override
  String domainAccessUnknown(String why) {
    return 'Some entries may be missing here: what you can open is not known yet. $why';
  }

  @override
  String booksChartsFailed(String why) {
    return 'This statement could not be drawn: $why';
  }

  @override
  String get formSavingTitle => 'Saving is in progress';

  @override
  String get formSavingBody =>
      'If you leave now, what you sent may still be saved and you will not see the result.';

  @override
  String get formLeave => 'Leave';

  @override
  String get formWait => 'Wait for the result';

  @override
  String get errMaybeSaved =>
      'Connection failed, and what you sent may have been saved. Check for it first, and send it again only if it is not there.';

  @override
  String get recordVersionMaybeMine =>
      'The connection dropped during an earlier save, so your edit may already be saved, or someone else changed the record. Load the server version and check it before saving again.';

  @override
  String get logoutAllFailed =>
      'The server did not confirm signing out your devices, and you are still signed in here. Try again, or sign out of this device only.';

  @override
  String get logoutAllTrackingStopped => 'Location tracking has stopped.';

  @override
  String get logoutTrackingUnsent =>
      'You are signed out. The server did not confirm your last tracking points, and they will not be sent.';

  @override
  String kpiTrendSay(String first, String last) {
    return 'Trend: from $first to $last';
  }

  @override
  String shortAbout(String amount) {
    return 'about $amount';
  }

  @override
  String shortThousand(String n) {
    return '$n thousand';
  }

  @override
  String shortMillion(String n) {
    return '$n million';
  }

  @override
  String shortBillion(String n) {
    return '$n billion';
  }

  @override
  String get salesDays => 'Each day of the last thirteen weeks';

  @override
  String get salesDayNone => 'Zero';

  @override
  String salesDayMost(String amount) {
    return 'Largest day $amount';
  }

  @override
  String salesDayLeast(String amount) {
    return 'Lowest day $amount';
  }

  @override
  String get salesDayDocs => 'Documents of this day';

  @override
  String get salesDaysTable => 'Days as a table';

  @override
  String get salesDay => 'Day';

  @override
  String salesDayAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get cosTitle => 'Companies compared';

  @override
  String get cosAbout => 'Each company\'s sales and weeks on one scale';

  @override
  String get cosEmpty => 'No company has sales figures.';

  @override
  String cosPeriod(String period, String before) {
    return '$period, against $before.';
  }

  @override
  String cosMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more companies are not shown here',
      one: '1 more company is not shown here',
    );
    return '$_temp0';
  }

  @override
  String get cosSilent => 'Companies with no figures';

  @override
  String cosWas(String amount) {
    return 'Was $amount';
  }

  @override
  String get cosNoBefore => 'The earlier figure is unknown';

  @override
  String get cosWhy => 'What changed it';

  @override
  String cosWeeks(int count, String currency) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0, $currency';
  }

  @override
  String cosScale(String low, String high) {
    return 'One scale for all companies: $low to $high. Touch a week to see its figures.';
  }

  @override
  String get cosWeek => 'Week';

  @override
  String get cosWeeksTable => 'Weeks as a table';

  @override
  String get decTitle => 'Decision files';

  @override
  String get decAbout =>
      'Options and evidence, what was expected and what happened';

  @override
  String get decOne => 'Decision file';

  @override
  String get decEmpty => 'There is no decision file you can read.';

  @override
  String decDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decisions are due for review',
      one: '1 decision is due for review',
    );
    return '$_temp0';
  }

  @override
  String decReviewOn(String day) {
    return 'Review on $day';
  }

  @override
  String get decNoReview => 'No review day';

  @override
  String get decDue => 'Due for review';

  @override
  String get decHidden =>
      'What was written in this decision is hidden from you: reasons, measure and statements.';

  @override
  String get decHiddenWord => 'Hidden from you';

  @override
  String get decOptions => 'Options';

  @override
  String get decMiddle =>
      'The mark in the middle of each bar is leaving things as they are. Hub works out the score from the written criteria.';

  @override
  String get decExpected => 'Expected and actual';

  @override
  String get decEvidence => 'Evidence';

  @override
  String get decWithheld => 'There is evidence you cannot see.';

  @override
  String get decNoProof => 'No evidence is attached to this decision.';

  @override
  String get decTasks => 'Follow-through';

  @override
  String get decTasksHidden => 'You cannot see tasks.';

  @override
  String get decNoTasks => 'No task is linked to this decision.';

  @override
  String get decBefore => 'Earlier rounds';

  @override
  String get decOnWeb =>
      'Approve the decision and record its outcome in Hub on the web.';

  @override
  String get decSureHigh => 'High confidence';

  @override
  String get decSureMedium => 'Medium confidence';

  @override
  String get decSureLow => 'Low confidence';

  @override
  String decRound(int n) {
    return 'Round $n';
  }

  @override
  String get decLacks => 'Before approval';

  @override
  String decWhy(String name) {
    return 'Why “$name” was chosen';
  }

  @override
  String get decNoWhy => 'No reason was written.';

  @override
  String get decChosen => 'Chosen';

  @override
  String get decAhead => 'In the lead';

  @override
  String decScore(String score) {
    return 'Score $score out of 100';
  }

  @override
  String decBetween(String low, String high) {
    return 'Between $low and $high once the rest is known';
  }

  @override
  String decKnown(String pct) {
    return 'No score yet: $pct% of it is known';
  }

  @override
  String decBlocked(String why) {
    return 'Blocked: $why';
  }

  @override
  String get decGain => 'Expected gain';

  @override
  String get decWorst => 'In the bad case';

  @override
  String get decCashNeed => 'Cash needed';

  @override
  String get decRisk => 'Risk';

  @override
  String get decMarks => 'Criteria';

  @override
  String decMark(String name, String weight) {
    return '$name, weight $weight%';
  }

  @override
  String get decBlocks => 'Blocks the option';

  @override
  String get decNoMeasure => 'How the outcome is measured was not written.';

  @override
  String get decHigher => 'Higher is better';

  @override
  String get decLower => 'Lower is better';

  @override
  String decTolerance(String pct) {
    return 'Margin $pct%';
  }

  @override
  String get decWasBefore => 'Before the decision';

  @override
  String get decWeExpected => 'Expected';

  @override
  String get decHappened => 'What happened';

  @override
  String get decNotRecorded => 'Not recorded';

  @override
  String decOff(String pct) {
    return '$pct from what was expected';
  }

  @override
  String get decNotCause =>
      'A change after the decision does not prove the decision caused it.';

  @override
  String decSeen(String day) {
    return 'Seen $day';
  }

  @override
  String get decOpenRecord => 'Open the record';

  @override
  String decAgreedOn(String day) {
    return 'Approved $day';
  }

  @override
  String decProofOf(String name) {
    return 'About “$name”';
  }

  @override
  String get figuresTaskKept => 'The task is saved';

  @override
  String get wfDay => 'Today and past days';

  @override
  String get wfDayAbout => 'What they hold, what waits, what ended, and search';

  @override
  String get wfDayNow => 'Today';

  @override
  String wfDayOf(String day) {
    return '$day';
  }

  @override
  String get wfDayBack => 'Back to today';

  @override
  String get wfDayPast =>
      'What was open on a past day is not kept, so it is not shown here.';

  @override
  String wfDayNone(String lists) {
    return 'Nothing in: $lists';
  }

  @override
  String wfDayHidden(String list, String why) {
    return '$list: $why';
  }

  @override
  String get wfFind => 'Search them and their work';

  @override
  String wfFound(String q) {
    return 'Results for “$q”';
  }

  @override
  String get wfFoundNone =>
      'No digital employee or work you can see by this name.';

  @override
  String get wfFoundOlder => 'Only the most recent work was searched.';

  @override
  String get wfLearning => 'Skills and knowledge';

  @override
  String get wfLearningAbout =>
      'What they read with, and what was approved for them';

  @override
  String get wfLearningWeb =>
      'Read only. Skills are stopped and knowledge is approved in Hub on the web.';

  @override
  String get wfLearningNone => 'No company you can see here';

  @override
  String get wfSkills => 'Skills';

  @override
  String wfSkillReads(String what) {
    return 'Reads: $what';
  }

  @override
  String get wfSkillStopped => 'Stopped';

  @override
  String wfSkillStoppedBy(String by, String day) {
    return 'Stopped by $by on $day';
  }

  @override
  String wfSkillBy(String who) {
    return 'Used by: $who';
  }

  @override
  String get wfSkillByNone => 'No one you can see uses it.';

  @override
  String wfSkillUsed(String n) {
    return 'Recent reads with it: $n';
  }

  @override
  String wfSkillEmpty(String n) {
    return 'Of these, without a result: $n';
  }

  @override
  String wfSkillLast(String day) {
    return 'Last on $day';
  }

  @override
  String wfSkillsIdle(int n) {
    return 'Skills no one uses ($n)';
  }

  @override
  String get wfKnowledge => 'Approved knowledge';

  @override
  String get wfKnowledgeNone =>
      'No approved knowledge you can see in this company.';

  @override
  String get wfKnowledgeOn => 'In use';

  @override
  String get wfKnowledgeOff => 'Not in use';

  @override
  String wfKnowledgeUntil(String day) {
    return 'Approved until $day';
  }

  @override
  String wfKnowledgeBy(String by) {
    return 'Approved by $by';
  }

  @override
  String wfKnowledgeOffice(String office) {
    return 'For the $office office only';
  }

  @override
  String get wfPlans => 'Work plans';

  @override
  String get wfPlan => 'Work plan';

  @override
  String get wfPlanAsk => 'Ask for work split among them';

  @override
  String get wfPlanAskDo => 'Show its plan';

  @override
  String get wfPlanAskNote =>
      'Nothing starts until you see the steps and assign them.';

  @override
  String get wfPlanWhat => 'What you need';

  @override
  String wfPlanBy(String by) {
    return 'Asked by $by';
  }

  @override
  String get wfPlanHidden => 'The request text is hidden from you';

  @override
  String wfPlanNever(String what) {
    return 'A digital employee will not do: $what. A person does it after reading.';
  }

  @override
  String get wfPlanBook => 'Playbook';

  @override
  String get wfPlanBookNone =>
      'The words did not match one playbook. Choose the closest.';

  @override
  String get wfPlanBookAmong =>
      'The request matches more than one playbook. Choose one.';

  @override
  String get wfPlanBookAll => 'All playbooks';

  @override
  String get wfPlanBookOther => 'Choose another playbook';

  @override
  String get wfPlanBookSet => 'Playbook chosen';

  @override
  String get wfPlanModel => 'Ask a model (has a cost)';

  @override
  String get wfPlanModelAsk => 'Ask a model which playbook fits?';

  @override
  String get wfPlanModelBody =>
      'It is asked once for this request, and it has a cost. You can still choose another.';

  @override
  String get wfPlanModelDo => 'Ask it';

  @override
  String get wfPlanModelDone => 'The model answered';

  @override
  String get wfPlanSteps => 'Steps';

  @override
  String wfPlanAccepted(int n, int all) {
    return '$n of $all accepted';
  }

  @override
  String get wfPlanNobody => 'No one';

  @override
  String get wfPlanWhoHidden => 'Who has it is hidden from you';

  @override
  String get wfPlanSkips => 'The plan goes on without it';

  @override
  String get wfPlanCostHidden => 'The cost is hidden from you';

  @override
  String get wfPlanWorkHidden => 'Its task is not visible to you';

  @override
  String wfPlanWhyNot(String why) {
    return 'It cannot be assigned as it is: $why';
  }

  @override
  String get wfPlanGive => 'Assign the steps';

  @override
  String get wfPlanGiveAsk => 'Assign the steps?';

  @override
  String get wfPlanGiveBody =>
      'Each step becomes a task in your name with the one who takes it, and its cost starts within their cap.';

  @override
  String get wfPlanGiven => 'Steps assigned';

  @override
  String get wfPlanDrop => 'Drop this plan';

  @override
  String get wfPlanDropAsk => 'Drop this plan?';

  @override
  String get wfPlanDropBody => 'None of its steps can be assigned after that.';

  @override
  String get wfPlanDropped => 'Plan dropped';

  @override
  String get wfReview => 'Independent review';

  @override
  String wfReviewOf(String verdict, String by) {
    return '$verdict, reviewed by $by';
  }

  @override
  String get wfReviewFault => 'Type of fault';

  @override
  String get wfReviewMine => 'You review it because you had no part in it.';

  @override
  String get wfReviewOk => 'Sound';

  @override
  String get wfReviewOkAsk => 'Is the draft sound?';

  @override
  String get wfReviewNote => 'A note, if any';

  @override
  String get wfReviewBad => 'It has a fault';

  @override
  String get wfReviewWhere => 'Where is the fault?';

  @override
  String get wfReviewSend => 'Record the review';

  @override
  String get wfReviewed => 'Review recorded';

  @override
  String get wfFaultFigure => 'Wrong figure';

  @override
  String get wfFaultMissing => 'Incomplete';

  @override
  String get wfFaultUnclear => 'Unclear';

  @override
  String get wfFaultOffTask => 'Not what was asked';

  @override
  String get wfFaultOther => 'Something else';

  @override
  String get wfMandate => 'The owner’s mandate';

  @override
  String wfMandateBy(String by) {
    return 'Written by $by';
  }

  @override
  String wfMandateUntil(String day) {
    return 'In force until $day';
  }

  @override
  String wfMandateRounds(String n, String all) {
    return 'Rounds: $n of $all';
  }

  @override
  String get wfMandateWeb => 'A mandate is written in Hub on the web.';

  @override
  String get wfMandateTake => 'Withdraw the mandate';

  @override
  String wfMandateTakeTitle(String who) {
    return 'Withdraw $who’s mandate? It stops at once.';
  }

  @override
  String get wfMandateWhy => 'Why withdraw it';

  @override
  String get wfMandateTakeDo => 'Withdraw it now';

  @override
  String get wfMandateTaken => 'Mandate withdrawn';

  @override
  String get wfVoices => 'Digital employees’ views';

  @override
  String get wfPapers => 'Digital employees’ meeting papers';

  @override
  String get wfVoicesNote =>
      'Advisory views that change neither the decision nor its options. Claims without evidence are marked.';

  @override
  String get wfPapersNote =>
      'What they propose is not a decision until a person adopts it.';

  @override
  String get wfVoicesNone => 'No one has been asked yet.';

  @override
  String wfVoicesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n views',
      one: '1 view',
      zero: 'No one asked yet',
    );
    return '$_temp0';
  }

  @override
  String wfPapersN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n papers',
      one: '1 paper',
      zero: 'No one asked yet',
    );
    return '$_temp0';
  }

  @override
  String wfVoiceAsked(String q) {
    return 'The question: $q';
  }

  @override
  String get wfVoiceChanged =>
      'Evidence this view was built on was withdrawn after it was written.';

  @override
  String wfVoiceCase(int n) {
    return 'In round $n of the decision';
  }

  @override
  String get wfVoiceLines => 'What it proposed';

  @override
  String wfVoiceLong(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n lines are too long to adopt here. Write them as decisions yourself.',
      one: '1 line is too long to adopt here. Write it as a decision yourself.',
    );
    return '$_temp0';
  }

  @override
  String get wfVoiceWork => 'Open its work';

  @override
  String get wfAdopt => 'Adopt as a decision';

  @override
  String get wfAdoptAsk => 'Adopt this as a decision in your name?';

  @override
  String get wfAdopted => 'Adopted';

  @override
  String get wfAdoptDone => 'Written to the decision log in your name';

  @override
  String get wfVoicesAsk => 'Ask for their views';

  @override
  String get wfPapersAsk => 'Ask for a meeting paper';

  @override
  String wfVoicesWho(int n) {
    return 'Who do you ask? Up to $n';
  }

  @override
  String get wfVoicesQuestion => 'A specific question (optional)';

  @override
  String get wfVoicesCap => 'Cost cap for the whole session, in US dollars';

  @override
  String get wfVoicesCapNote => 'Split equally among them.';

  @override
  String get wfVoicesDo => 'Ask them';

  @override
  String get wfVoicesAsked => 'Question sent';

  @override
  String get lawChanges => 'Changes in official texts';

  @override
  String lawChangesWait(int n) {
    return 'Waiting for someone to look: $n';
  }

  @override
  String get lawChangesNone => 'No change is waiting.';

  @override
  String lawChangesShown(int n, int all) {
    return 'Showing the oldest $n of $all.';
  }

  @override
  String get lawChangesWeb =>
      'Read only. Looking into a change is recorded in Hub on the web.';

  @override
  String lawChangeSeen(String day) {
    return 'Noticed on $day';
  }

  @override
  String lawChangeSince(String day) {
    return 'Last read before it on $day';
  }

  @override
  String lawChangeGone(int n) {
    return 'Removed: $n';
  }

  @override
  String lawChangeNew(int n) {
    return 'Added: $n';
  }

  @override
  String lawChangeLine(String n) {
    return 'Line $n';
  }

  @override
  String lawChangeKept(int n, int all) {
    return '$n of $all were kept.';
  }

  @override
  String get lawChangeRules => 'Approved rules that rest on it';

  @override
  String get lawChangeNoRules =>
      'No approved rule rested on it when it was noticed.';

  @override
  String get lawRuleWaits => 'Needs a look';

  @override
  String get lawRules => 'Approved rules';

  @override
  String get lawRulesAbout => 'What they say about this entity';

  @override
  String lawRulesOn(String day) {
    return 'On $day';
  }

  @override
  String get lawRulesCovers => 'What they cover';

  @override
  String get lawRulesLacks => 'What they do not cover';

  @override
  String lawRulesCountry(String code) {
    return 'Country: $code';
  }

  @override
  String get lawRulesNone =>
      'No approved rule is in force on this day. That does not mean nothing is required.';

  @override
  String lawRuleVersion(String rule, int n) {
    return '$rule, version $n';
  }

  @override
  String lawRuleReview(String why) {
    return 'Needs a look: $why';
  }

  @override
  String get lawRuleMissing => 'What is missing';

  @override
  String get lawRuleUnverified => 'Built on facts that were not verified.';

  @override
  String lawRuleFrom(String day) {
    return 'In force from $day';
  }

  @override
  String lawRuleUntil(String day) {
    return 'Until $day';
  }

  @override
  String get lawRuleSources => 'Sources';

  @override
  String get lawRuleQuestions => 'What the file does not say';

  @override
  String get lawRuleQuestionsWeb =>
      'Answered in Hub on the web, where they are counted.';

  @override
  String get wfVoicesEarlier =>
      'Your earlier question had arrived, so this one was not sent.';
}
