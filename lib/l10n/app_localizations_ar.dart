// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Lynomia Hub';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMyWork => 'مهامي';

  @override
  String get navDomains => 'المجالات';

  @override
  String get navSearch => 'البحث';

  @override
  String get navAccount => 'حسابي';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCreate => 'إنشاء';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionOpen => 'فتح';

  @override
  String get actionSend => 'إرسال';

  @override
  String get actionRefresh => 'تحديث';

  @override
  String get actionLogin => 'تسجيل الدخول';

  @override
  String get actionLogout => 'تسجيل الخروج';

  @override
  String get actionLogoutAll => 'الخروج من كل الجلسات';

  @override
  String get actionApprove => 'اعتماد';

  @override
  String get actionReject => 'رفض';

  @override
  String get actionShowAll => 'عرض الكل';

  @override
  String get stateLoading => 'جارٍ التحميل…';

  @override
  String get stateEmpty => 'لا عناصر لعرضها';

  @override
  String get stateOffline => 'لا اتصال بالإنترنت';

  @override
  String get stateOfflineCached => 'أنت دون اتصال — تُعرض نسخة مخبأة';

  @override
  String get stateError => 'حدث خطأ';

  @override
  String get stateSyncing => 'جارٍ المزامنة…';

  @override
  String stateLastSynced(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get requiresConnection => 'يتطلب اتصالاً بالإنترنت';

  @override
  String get loginTitle => 'تسجيل الدخول إلى Lynomia';

  @override
  String get loginEmail => 'البريد الإلكتروني';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get loginInvalidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get loginRequired => 'هذا الحقل مطلوب';

  @override
  String get mfaTitle => 'التحقق بخطوتين';

  @override
  String get mfaHint => 'أدخل رمز التحقق من تطبيق المصادقة';

  @override
  String get mfaCode => 'رمز التحقق';

  @override
  String get mfaExpired => 'انتهت مهلة التحدي — أعد تسجيل الدخول';

  @override
  String get stepUpTitle => 'تأكيد الهوية';

  @override
  String get stepUpPassword => 'أدخل كلمة المرور للمتابعة';

  @override
  String get stepUpTotp => 'أدخل رمز التحقق الحالي للمتابعة';

  @override
  String get biometricUnlockTitle => 'فتح Lynomia Hub';

  @override
  String get biometricUnlockReason => 'افتح القفل للوصول إلى جلستك';

  @override
  String get biometricPrefTitle => 'الفتح بالبصمة/الوجه';

  @override
  String get biometricPrefSubtitle =>
      'قفل محلي على هذا الجهاز — لا يُرسل شيء للخادم';

  @override
  String get sessionExpired => 'انتهت الجلسة — سجّل الدخول من جديد';

  @override
  String get sessionRevoked =>
      'جلستك لم تعد صالحة — أُبطلت من جهاز آخر أو من الإدارة';

  @override
  String get accountRestricted => 'الحساب مقيد — راجع الإدارة';

  @override
  String get maintenanceTitle => 'صيانة مجدولة';

  @override
  String get maintenanceBody => 'الخادم في صيانة مؤقتة. حاول لاحقاً.';

  @override
  String get lockdownTitle => 'قفل أمني';

  @override
  String get lockdownBody => 'الدخول موقوف مؤقتاً بقرار أمني.';

  @override
  String get updateRequiredTitle => 'تحديث مطلوب';

  @override
  String get updateRequiredBody =>
      'إصدار التطبيق أقدم من الحد الأدنى المدعوم. حدّث للمتابعة.';

  @override
  String get updateStoreButton => 'فتح المتجر';

  @override
  String get updateStoreNotConfigured =>
      'رابط المتجر غير مهيأ بعد — تواصل مع الدعم للحصول على الإصدار الأحدث.';

  @override
  String get serverUnavailable => 'تعذر الوصول إلى الخادم';

  @override
  String get homeAttention => 'يتطلب انتباهك';

  @override
  String get homeDue => 'تقترب مواعيدها';

  @override
  String get homeMyTasks => 'مهامي المفتوحة';

  @override
  String get homeProjects => 'مشاريعي';

  @override
  String get homeRecent => 'آخر النشاطات';

  @override
  String get homeApprovalsPending => 'اعتمادات معلقة';

  @override
  String get myWorkTitle => 'مهامي';

  @override
  String get myWorkTasks => 'المهام المسندة إليّ';

  @override
  String get myWorkApprovals => 'الاعتمادات';

  @override
  String get myWorkNotifications => 'الإشعارات';

  @override
  String get myWorkMessages => 'الرسائل';

  @override
  String get domainsTitle => 'المجالات';

  @override
  String get searchTitle => 'البحث';

  @override
  String get searchHint => 'ابحث في كل ما تراه…';

  @override
  String get searchMinChars => 'أدخل حرفين على الأقل';

  @override
  String get searchNoResults => 'لا نتائج مطابقة';

  @override
  String get accountTitle => 'حسابي';

  @override
  String get accountSessions => 'أين حسابك مفتوح';

  @override
  String get accountSessionCurrent => 'الجلسة الحالية';

  @override
  String get accountSessionRevoke => 'إبطال الجلسة';

  @override
  String get accountContext => 'سياق العرض';

  @override
  String get accountContextCompany => 'الشركة';

  @override
  String get accountContextClient => 'العميل';

  @override
  String get accountContextAll => 'الكل (بلا تضييق)';

  @override
  String get accountLanguage => 'اللغة';

  @override
  String get accountTheme => 'المظهر';

  @override
  String get accountThemeSystem => 'حسب النظام';

  @override
  String get accountThemeLight => 'فاتح';

  @override
  String get accountThemeDark => 'داكن';

  @override
  String get accountSecurity => 'الأمان';

  @override
  String get accountNotificationPrefs => 'تفضيلات الإشعار';

  @override
  String get accountPushStatus => 'الإشعارات الفورية';

  @override
  String get pushNotConfigured => 'غير مهيأة — تتطلب إعداد مزود الدفع';

  @override
  String get pushRegistered => 'مفعلة على هذا الجهاز';

  @override
  String get diagnosticsTitle => 'تشخيص المطور';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل مقروءاً';

  @override
  String get notificationsEmpty => 'لا إشعارات';

  @override
  String get notificationsUnreadOnly => 'غير المقروء فقط';

  @override
  String get messagesTitle => 'الرسائل';

  @override
  String get messagesEmpty => 'لا محادثات بعد';

  @override
  String get messagesHint => 'اكتب رسالة…';

  @override
  String get messageDeleted => 'حُذفت رسالة';

  @override
  String get commentsTitle => 'التعليقات';

  @override
  String get commentsEmpty => 'لا تعليقات بعد';

  @override
  String get commentsHint => 'أضف تعليقاً…';

  @override
  String get commentInternal => 'داخلي';

  @override
  String get commentPinned => 'مثبت';

  @override
  String get commentResolved => 'محلول';

  @override
  String get approvalsTitle => 'الاعتمادات';

  @override
  String get approvalsEmpty => 'لا طلبات معلقة';

  @override
  String get approvalRejectReason => 'سبب الرفض (اختياري)';

  @override
  String get approvalDecided => 'قرارك سُجل';

  @override
  String get approvalStale =>
      'الطلب تقادم — تغير السجل بعد تقديمه. حدّث ثم قرر.';

  @override
  String get approvalQueued =>
      'العملية محمية بالموافقات — صُفَّ طلبك للمعتمدين';

  @override
  String get approvalOpenTarget => 'فتح السجل الهدف';

  @override
  String get recordTitle => 'السجل';

  @override
  String get recordOverview => 'نظرة';

  @override
  String get recordFields => 'الحقول';

  @override
  String get recordActions => 'الإجراءات';

  @override
  String get recordComments => 'التعليقات';

  @override
  String get recordAttachments => 'المرفقات';

  @override
  String get recordVersionConflictTitle => 'تعارض نسخة';

  @override
  String recordVersionConflictBody(String server) {
    return 'عدّل غيرك هذا السجل بعدما فتحته (نسخة الخادم $server). حدّث ثم أعد تعديلك.';
  }

  @override
  String get recordVersionConflictReload => 'تحميل نسخة الخادم';

  @override
  String get recordDeleteConfirm => 'حذف السجل؟ يُنقل إلى السلة.';

  @override
  String get recordDeleted => 'نُقل إلى السلة';

  @override
  String get recordSaved => 'حُفظ';

  @override
  String get recordCreated => 'أُنشئ';

  @override
  String get recordNotFound => 'السجل غير موجود أو خارج نطاقك';

  @override
  String get recordNoAccess => 'لا صلاحية لك هنا';

  @override
  String get actionDestructiveConfirm =>
      'إجراء لا يُتراجع عنه بسهولة — متابعة؟';

  @override
  String get actionNeedsApproval => 'سيُصفّ طلب موافقة';

  @override
  String get actionDone => 'نُفذ';

  @override
  String get actionsEmpty => 'لا إجراءات متاحة لحالة السجل الحالية';

  @override
  String moduleSearchHint(String module) {
    return 'بحث في $module…';
  }

  @override
  String get moduleSort => 'الفرز';

  @override
  String fieldRequired(String field) {
    return 'حقل $field مطلوب';
  }

  @override
  String get fieldReadOnly => 'قراءة فقط';

  @override
  String get fieldSecretMasked => 'قيمة سرية — لا تُنسخ تلقائياً';

  @override
  String get fieldNoValue => '—';

  @override
  String get fieldPickDate => 'اختر تاريخاً';

  @override
  String fieldPickReference(String module) {
    return 'اختر من $module';
  }

  @override
  String get fieldAttachmentViaTab =>
      'تُدار الملفات من تبويب المرفقات بعد الحفظ';

  @override
  String get filesUpload => 'رفع ملف';

  @override
  String get filesCamera => 'الكاميرا';

  @override
  String get filesGallery => 'مكتبة الصور';

  @override
  String get filesDocument => 'المستندات';

  @override
  String filesUploading(String percent) {
    return 'جارٍ الرفع $percent٪';
  }

  @override
  String get filesUploadFailed => 'تعذر الرفع';

  @override
  String get filesUploadDone => 'رُفع وأُرفق';

  @override
  String get filesDownload => 'تنزيل';

  @override
  String get filesEmpty => 'لا مرفقات';

  @override
  String get scannerTitle => 'الماسح';

  @override
  String get scannerHint => 'وجّه الكاميرا نحو رمز QR أو باركود';

  @override
  String get scannerNotFound => 'لا سجل مطابق لهذا الرمز ضمن نطاقك';

  @override
  String get trackingTitle => 'التتبع الميداني';

  @override
  String get trackingStart => 'بدء التتبع';

  @override
  String get trackingEnd => 'إنهاء التتبع';

  @override
  String get trackingActive => 'جلسة تتبع نشطة';

  @override
  String get trackingConsent =>
      'أوافق على مشاركة موقعي أثناء هذه الجلسة الظاهرة، وتنتهي بإنهائها';

  @override
  String trackingPointsSent(int count) {
    return 'نقاط مرسلة: $count';
  }

  @override
  String get trackingPermissionDenied =>
      'إذن الموقع مرفوض — فعّله من إعدادات النظام';

  @override
  String get errUnauthenticated => 'بيانات الدخول غير صحيحة';

  @override
  String get errForbidden => 'لا صلاحية لك على هذه العملية';

  @override
  String get errNotFound => 'غير موجود أو خارج نطاقك';

  @override
  String get errValidation => 'تحقق من الحقول المعلمة';

  @override
  String get errRateLimited => 'محاولات كثيرة — انتظر قليلاً';

  @override
  String get errServer => 'خطأ في الخادم — حاول لاحقاً';

  @override
  String get errNetwork => 'تعذر الاتصال — تحقق من الشبكة';

  @override
  String errRequestId(String id) {
    return 'معرف الطلب: $id';
  }

  @override
  String unreadBadge(int count) {
    return '$count غير مقروء';
  }

  @override
  String get pinnedTitle => 'مثبتاتي';

  @override
  String get webOnlyDestination => 'وجهة ويب — تُفتح في المتصفح';

  @override
  String get confirmLogout => 'تسجيل الخروج من هذا الجهاز؟';

  @override
  String get confirmLogoutAll => 'الخروج من كل الأجهزة والجلسات؟';

  @override
  String get portalTitle => 'بوابة العميل';

  @override
  String get portalYourSpace => 'مساحتك';

  @override
  String get portalEngagements => 'الارتباطات';

  @override
  String get portalProjects => 'المشاريع';

  @override
  String get portalDocuments => 'الوثائق المشتركة';

  @override
  String get portalInvoices => 'الفواتير';

  @override
  String get portalConversations => 'المحادثات';

  @override
  String get portalYourOrgs => 'منظماتك';

  @override
  String get portalEmptyWorld =>
      'لا وصول فعّالاً لحسابك بعد — تواصل مع مسؤولك لدى الشركة';

  @override
  String get portalClientNote => 'ملاحظة لك';

  @override
  String get invoiceTotal => 'الإجمالي';

  @override
  String get invoicePaid => 'المدفوع';

  @override
  String get invoiceState => 'الحالة';

  @override
  String get invoiceDue => 'تاريخ الاستحقاق';

  @override
  String get invoiceDate => 'التاريخ';

  @override
  String get invoiceKind => 'النوع';

  @override
  String get projectProgress => 'نسبة الإنجاز';

  @override
  String get projectStatus => 'الحالة';

  @override
  String get projectPriority => 'الأولوية';

  @override
  String get projectStart => 'تاريخ البدء';

  @override
  String get projectLaunchExpected => 'الإطلاق المتوقع';

  @override
  String get projectLaunchActual => 'الإطلاق الفعلي';

  @override
  String get projectEngagement => 'الارتباط';

  @override
  String get projectClient => 'العميل';

  @override
  String get docCategory => 'التصنيف';

  @override
  String get docNo => 'رقم الوثيقة';

  @override
  String get docIssueDate => 'تاريخ الإصدار';

  @override
  String get docExpiry => 'تاريخ الانتهاء';

  @override
  String get docRenewal => 'التجديد';

  @override
  String get conversationWrite => 'اكتب رسالة…';

  @override
  String get conversationEmpty => 'لا رسائل بعد';

  @override
  String get activationTitle => 'تفعيل الحساب';

  @override
  String activationIntro(String email) {
    return 'أنشئ كلمة مرورك لحساب $email';
  }

  @override
  String get activationOtp => 'رمز التحقق (٦ أرقام)';

  @override
  String get activationPassword => 'كلمة المرور الجديدة';

  @override
  String get activationPasswordConfirm => 'تأكيد كلمة المرور';

  @override
  String get activationSubmit => 'تفعيل الحساب';

  @override
  String get activationExpired =>
      'انتهت صلاحية رابط التفعيل — اطلب دعوة جديدة من مسؤولك لدى الشركة';

  @override
  String get activationDone =>
      'تم تفعيل حسابك — سجّل الدخول بكلمة مرورك الجديدة';

  @override
  String get activationPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get membersTitle => 'أعضاء العميل';

  @override
  String get membersInvite => 'دعوة عضو';

  @override
  String get membersEmail => 'البريد الإلكتروني';

  @override
  String get membersNameOptional => 'الاسم (اختياري)';

  @override
  String get membersRole => 'الدور';

  @override
  String get membersRevoke => 'سحب الوصول';

  @override
  String get membersRevokeConfirm =>
      'أتريد سحب وصول هذا العضو؟ يسري التعليق فوراً.';

  @override
  String get membersChangeRole => 'تغيير الدور';

  @override
  String get membersInviteSent =>
      'أُرسلت الدعوة برسالة تفعيل — لا كلمة سر تُرسل أبداً';

  @override
  String get membersStatusInvited => 'مدعو';

  @override
  String get membersStatusActive => 'فعّال';

  @override
  String get membersStatusSuspended => 'معلَّق';

  @override
  String get membersActivatedYes => 'فعّل حسابه';

  @override
  String get membersActivatedNo => 'لم يفعّل حسابه بعد';

  @override
  String get roleOwner => 'مالك';

  @override
  String get roleLead => 'مسؤول رئيسي';

  @override
  String get roleTechnical => 'تقني';

  @override
  String get roleFinance => 'مالي';

  @override
  String get roleViewer => 'مشاهد';

  @override
  String homeGreeting(String name) {
    return 'أهلاً $name';
  }

  @override
  String get homeTurn => 'الدور عليك';

  @override
  String homeTurnCount(int n) {
    return '$n تنتظر منك';
  }

  @override
  String homeLateCount(int n) {
    return '$n متأخرة';
  }

  @override
  String get homeClear => 'لا شيء ينتظرك الآن';

  @override
  String get homeClearHint => 'سيظهر هنا كل طلب أو مهمة يأتي دورك فيها';

  @override
  String get homeNumbers => 'المنشأة الآن';

  @override
  String homeNewWeek(int n) {
    return '$n هذا الأسبوع';
  }

  @override
  String get homeAutomation => 'الأتمتة خلال 14 يوماً';

  @override
  String homeAutomationRuns(int n) {
    return '$n تنفيذ';
  }

  @override
  String homeAutomationFailed(int n) {
    return '$n فشلت';
  }

  @override
  String get homeTasksByStatus => 'المهام حسب الحالة';

  @override
  String dayRuns(String day, int n, int m) {
    return '$day: $n نجحت، $m فشلت';
  }

  @override
  String get centersTitle => 'مراكز التشغيل';

  @override
  String get toolsTitle => 'أدواتي';

  @override
  String get flowsTitle => 'المسارات';

  @override
  String get flowsAbout => 'ما الذي يعمل وحده وما الذي تعطل';

  @override
  String get flowsEmpty => 'لا مسارات بهذا الترشيح';

  @override
  String get flowsAll => 'الكل';

  @override
  String get flowsOn => 'تعمل';

  @override
  String get flowsOff => 'متوقفة';

  @override
  String get flowsSearch => 'ابحث باسم المسار';

  @override
  String get flowTrigger => 'يبدأ حين';

  @override
  String get flowCondition => 'بشرط';

  @override
  String get flowRuns => 'سجل التنفيذ';

  @override
  String get flowRunsEmpty => 'لم ينفذ هذا المسار بعد';

  @override
  String get flowEnable => 'تشغيل المسار';

  @override
  String get flowDisable => 'إيقاف المسار';

  @override
  String get flowDisableBody =>
      'لن يُنفذ عند الأحداث القادمة حتى تعيد تشغيله. ما نُفذ لا يتراجع.';

  @override
  String get flowEnabledDone => 'المسار يعمل';

  @override
  String get flowDisabledDone => 'المسار متوقف';

  @override
  String flowRecent(int n) {
    return 'آخر $n تنفيذ';
  }

  @override
  String get flowOpenRecord => 'فتح السجل';

  @override
  String get flowNever => 'لم ينفذ';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get kpisTitle => 'المؤشرات';

  @override
  String get kpisAbout => 'القيمة والهدف والاتجاه';

  @override
  String get kpisEmpty => 'لا مؤشرات في نطاقك';

  @override
  String kpiTarget(String value) {
    return 'الهدف $value';
  }

  @override
  String kpiOwner(String name) {
    return 'المسؤول $name';
  }

  @override
  String get kpiOnTrack => 'على الهدف';

  @override
  String get kpiWarn => 'قريبة منه';

  @override
  String get kpiOff => 'بعيدة عنه';

  @override
  String get kpiNoData => 'بلا قراءة';

  @override
  String get integrationsTitle => 'التكاملات';

  @override
  String get integrationsAbout => 'حالة كل وصلة وآخر مزامنة';

  @override
  String integrationLastOk(String time) {
    return 'آخر نجاح $time';
  }

  @override
  String integrationLastFail(String time) {
    return 'آخر فشل $time';
  }

  @override
  String get securityTitle => 'مركز الأمن';

  @override
  String get securityAbout => 'الفحوص والتجميد والجلسات الحية';

  @override
  String securityScore(int n) {
    return 'درجة الوضع الأمني $n من 100';
  }

  @override
  String get securityChecks => 'الفحوص';

  @override
  String get securityFix => 'الحل';

  @override
  String get securityFreezes => 'التجميد الفوري';

  @override
  String get securityFreezeBody => 'يسري فوراً على كل المستخدمين حتى ترفعه.';

  @override
  String get securityFreeze => 'تجميد';

  @override
  String get securityUnfreeze => 'رفع التجميد';

  @override
  String get securityFrozen => 'مجمد';

  @override
  String get securityRunning => 'يعمل';

  @override
  String get securitySessions => 'الجلسات';

  @override
  String get securityLive => 'حية الآن';

  @override
  String get securityRevokeBody =>
      'يُطرد هذا الجهاز فوراً ويحتاج دخولاً جديداً.';

  @override
  String get securityRevoked => 'أُبطلت الجلسة';

  @override
  String get activityTitle => 'سجل النشاط';

  @override
  String get activityAbout => 'من فعل ماذا ومتى';

  @override
  String get teamTitle => 'الفريق';

  @override
  String get teamAbout => 'الأقسام ومن يحتاج انتباهاً';

  @override
  String get teamAlerts => 'يحتاج انتباهك';

  @override
  String teamMembers(int n) {
    return '$n عضو';
  }

  @override
  String teamManager(String name) {
    return 'المدير $name';
  }

  @override
  String get workdayTitle => 'يوم العمل';

  @override
  String get workdayAbout => 'الحضور والتقرير اليومي';

  @override
  String get workdayCheckIn => 'تسجيل الحضور';

  @override
  String get workdayCheckOut => 'تسجيل الانصراف';

  @override
  String get workdayMode => 'أين تعمل اليوم؟';

  @override
  String get workdayShareLocation => 'إرفاق موقعي مع التسجيل';

  @override
  String workdayIn(String time) {
    return 'حضرت $time';
  }

  @override
  String workdayOut(String time) {
    return 'انصرفت $time';
  }

  @override
  String get workdayNotYet => 'لم تسجل حضورك بعد';

  @override
  String get workdayNoProfile =>
      'حسابك غير مربوط بملف موظف، فلا حضور يُسجل عليه. اطلب الربط من الموارد البشرية.';

  @override
  String get workdayReport => 'التقرير اليومي';

  @override
  String get workdayReportNeeded => 'مطلوب منك اليوم';

  @override
  String get workdayReportSent => 'أُرسل';

  @override
  String get workdayReportWrite => 'كتابة التقرير';

  @override
  String get workdayReportEmpty => 'لم تكتب شيئاً لهذا اليوم بعد';

  @override
  String workdayDeadline(String time) {
    return 'آخر موعد $time';
  }

  @override
  String get workdayPast => 'فات الموعد';

  @override
  String workdayHours(String value) {
    return '$value ساعة';
  }

  @override
  String get workdayChecked => 'سُجل';

  @override
  String get reportsTitle => 'تقارير الفريق';

  @override
  String get reportsAbout => 'مراجعة ما أُنجز اليوم';

  @override
  String get reportsMine => 'تقاريري';

  @override
  String get reportsTeam => 'الفريق';

  @override
  String get reportsEmpty => 'لا تقارير لهذا اليوم';

  @override
  String reportsMissing(int n) {
    return '$n لم يرسلوا';
  }

  @override
  String get reportsAccept => 'قبول';

  @override
  String get reportsRevise => 'طلب تعديل';

  @override
  String get reportsReopen => 'إعادة فتح';

  @override
  String get reportsFeedback => 'ما الذي يحتاج تعديلاً؟';

  @override
  String get reportsReviewed => 'سُجلت المراجعة';

  @override
  String get reportsNext => 'التالي';

  @override
  String get reportsProblems => 'العوائق';

  @override
  String get agendaTitle => 'المواعيد';

  @override
  String get agendaAbout => 'كل تاريخ في السجلات على يومه';

  @override
  String get agendaCalendar => 'التقويم';

  @override
  String get agendaAlerts => 'ينتهي قريباً';

  @override
  String get agendaDayEmpty => 'لا مواعيد في هذا اليوم';

  @override
  String get agendaLate => 'متأخرة';

  @override
  String get agendaWeek => 'خلال أسبوع';

  @override
  String get agendaMonth => 'خلال شهر';

  @override
  String get agendaAlertsEmpty => 'لا شيء ينتهي قريباً';

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يوماً',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'بعد $_temp0';
  }

  @override
  String daysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يوماً',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوماً',
    );
    return 'متأخر $_temp0';
  }

  @override
  String get dueToday => 'اليوم';

  @override
  String get custodyTitle => 'عهدتي ووثائقي';

  @override
  String get custodyAbout => 'الأجهزة المسلمة إليك ووثائقك';

  @override
  String get custodyAssets => 'الأجهزة';

  @override
  String get custodyDocs => 'الوثائق';

  @override
  String get custodyEmpty => 'لا عهدة مسجلة عليك';

  @override
  String get custodyDocsEmpty => 'لا وثائق في ملفك';

  @override
  String get custodyPending => 'بانتظار إقرارك بالاستلام';

  @override
  String get custodyAck => 'تأكيد الاستلام';

  @override
  String get custodyAcked => 'سُجل استلامك';

  @override
  String get custodyHandover => 'تسليم لموظف آخر';

  @override
  String get custodyRecover => 'استرجاع العهدة';

  @override
  String get custodyTo => 'إلى من؟';

  @override
  String get custodyNote => 'ملاحظة (اختياري)';

  @override
  String get inventoryTitle => 'الجرد';

  @override
  String get inventoryAbout => 'مسح الأصول ومطابقتها';

  @override
  String get inventoryStart => 'بدء جرد جديد';

  @override
  String get inventoryStartBody =>
      'تُجمد قائمة الأصول الحالية لتُطابق بما تمسحه.';

  @override
  String get inventoryEmpty => 'لا جلسات جرد بعد';

  @override
  String get inventoryScan => 'مسح أصل';

  @override
  String get inventoryCode => 'رمز الأصل';

  @override
  String get inventoryReconcile => 'مطابقة';

  @override
  String get inventoryClose => 'إغلاق الجلسة';

  @override
  String get inventoryCloseBody => 'تُقفل النتيجة ولا تُقبل مسحات بعدها.';

  @override
  String inventoryBy(String name) {
    return 'بدأها $name';
  }

  @override
  String inventoryCounts(int n, int m) {
    return '$n أصل، $m مسحة';
  }

  @override
  String get askTitle => 'اسأل Hub';

  @override
  String get askAbout => 'إجابة من بياناتك بصلاحياتك';

  @override
  String get askHint => 'اكتب سؤالك…';

  @override
  String get askEmpty => 'اسأل عن أي شيء تراه في النظام';

  @override
  String get askEmptyHint => 'مثل: ما الفواتير المتأخرة هذا الشهر؟';

  @override
  String get askSources => 'المصادر';

  @override
  String get askThreads => 'المحادثات السابقة';

  @override
  String get askNew => 'سؤال جديد';

  @override
  String get askThinking => 'يبحث في بياناتك…';

  @override
  String get askDelete => 'حذف المحادثة';

  @override
  String get channelsTitle => 'القنوات';

  @override
  String get channelsDirect => 'المباشرة';

  @override
  String get channelsAll => 'القنوات والمجموعات';

  @override
  String get channelsEmpty => 'لست في أي قناة بعد';

  @override
  String get channelsEmptyHint => 'انضم إلى قناة من الدليل أو أنشئ واحدة';

  @override
  String get channelsDirectory => 'دليل القنوات';

  @override
  String get channelsDirectoryEmpty => 'لا قنوات متاحة للانضمام';

  @override
  String get channelsJoin => 'انضمام';

  @override
  String get channelsJoined => 'انضممت';

  @override
  String get channelsNew => 'قناة جديدة';

  @override
  String get channelsNewGroup => 'مجموعة جديدة';

  @override
  String get channelsName => 'اسم القناة';

  @override
  String get channelsPrivate => 'خاصة بمن أدعوهم';

  @override
  String get channelsMembers => 'الأعضاء';

  @override
  String get channelsAddMember => 'إضافة عضو';

  @override
  String get channelsRemoveMember => 'إزالة العضو';

  @override
  String get channelsRemoveBody => 'يفقد الوصول إلى القناة فوراً.';

  @override
  String get channelsNotify => 'الإشعارات';

  @override
  String get channelsNotifyAll => 'كل الرسائل';

  @override
  String get channelsNotifyMentions => 'الإشارات فقط';

  @override
  String get channelsNotifyMuted => 'كتم';

  @override
  String get channelsFavorite => 'تثبيت أعلى القائمة';

  @override
  String get channelsArchive => 'أرشفة القناة';

  @override
  String get channelsArchiveBody =>
      'تختفي من قوائم الأعضاء ويبقى محتواها محفوظاً.';

  @override
  String get channelsLeave => 'مغادرة المجموعة';

  @override
  String get channelsPeople => 'اختر الأشخاص';

  @override
  String get channelsFirstMessage => 'أول رسالة';

  @override
  String get channelsStart => 'بدء المجموعة';

  @override
  String get channelsReadOnly => 'القراءة فقط في هذه القناة';

  @override
  String get messageNew => 'رسالة جديدة';

  @override
  String get messageEdit => 'تعديل الرسالة';

  @override
  String get messageEdited => 'معدلة';

  @override
  String get messageDelete => 'حذف الرسالة';

  @override
  String get messageDeleteBody => 'يبقى مكانها أثر «حُذفت رسالة».';

  @override
  String get messageCopy => 'نسخ';

  @override
  String get messageCopied => 'نُسخ النص';

  @override
  String get messageSave => 'حفظ للرجوع إليها';

  @override
  String get messageSaved => 'حُفظت';

  @override
  String get messageReply => 'رد';

  @override
  String messageTyping(String name) {
    return '$name يكتب…';
  }

  @override
  String get messageRead => 'قُرئت';

  @override
  String get savedTitle => 'المحفوظات';

  @override
  String get savedAbout => 'رسائل وتعليقات حفظتها للرجوع إليها';

  @override
  String get savedEmpty => 'لم تحفظ شيئاً بعد';

  @override
  String get savedEmptyHint => 'اضغط مطولاً على أي رسالة ثم «حفظ للرجوع إليها»';

  @override
  String get savedRemove => 'إزالة من المحفوظات';

  @override
  String get savedGone => 'لم تعد متاحة لك';

  @override
  String get commentPin => 'تثبيت';

  @override
  String get commentUnpin => 'إلغاء التثبيت';

  @override
  String get commentResolve => 'تعليم كمحلول';

  @override
  String get commentReopen => 'إعادة فتح';

  @override
  String get commentToTask => 'تحويل إلى مهمة';

  @override
  String get commentToTaskDone => 'أُنشئت المهمة';

  @override
  String get commentInternalToggle => 'داخلي (لا يراه العميل)';

  @override
  String commentReplyTo(String name) {
    return 'رد على $name';
  }

  @override
  String get searchRecords => 'السجلات';

  @override
  String get searchMessages => 'الرسائل';

  @override
  String get searchIntro => 'ابحث في كل ما تراه';

  @override
  String get searchIntroHint => 'سجلات، أسماء، أرقام، ورسائل';

  @override
  String get searchTryOther => 'جرّب كلمة أقصر أو رقماً';

  @override
  String recordEmptyFields(int n) {
    return 'حقول فارغة ($n)';
  }

  @override
  String get recordStage => 'المرحلة';

  @override
  String get recordNext => 'الخطوة التالية';

  @override
  String get recordHistory => 'سجل النسخ';

  @override
  String recordVersion(int n) {
    return 'النسخة $n';
  }

  @override
  String get recordVersionCurrent => 'الحالية';

  @override
  String get recordRestoreVersion => 'استعادة هذه النسخة';

  @override
  String get recordRestoreBody =>
      'تعود قيم الحقول كما كانت فيها، وتُسجل نسخة جديدة.';

  @override
  String recordChanged(String fields) {
    return 'تغيّر: $fields';
  }

  @override
  String get recordMore => 'المزيد';

  @override
  String get recordShareLink => 'نسخ الرابط';

  @override
  String get recordShareDone => 'نُسخ الرابط';

  @override
  String get leaveApprove => 'الموافقة على الإجازة';

  @override
  String get leaveReject => 'رفض الإجازة';

  @override
  String get leaveReason => 'سبب الرفض';

  @override
  String get payTitle => 'تسجيل دفعة';

  @override
  String get payAmount => 'المبلغ';

  @override
  String payRemaining(String value) {
    return 'المتبقي $value';
  }

  @override
  String get payBank => 'الحساب';

  @override
  String get payDate => 'تاريخ الدفع';

  @override
  String get payRef => 'المرجع (اختياري)';

  @override
  String get payDone => 'سُجلت الدفعة';

  @override
  String get payTooMuch => 'المبلغ أكبر من المتبقي';

  @override
  String get payInvalid => 'أدخل مبلغاً صحيحاً';

  @override
  String get quoteSend => 'إرسال العرض';

  @override
  String get quoteAccept => 'تسجيل قبول العرض';

  @override
  String get purchaseReceive => 'استلام المشتريات';

  @override
  String listCount(int n) {
    return '$n سجل';
  }

  @override
  String get listFilterAll => 'كل الحالات';

  @override
  String get listEmpty => 'لا سجلات هنا بعد';

  @override
  String get listEmptyFilter => 'لا سجلات بهذا الترشيح';

  @override
  String get listNewest => 'الأحدث أولاً';

  @override
  String get formDiscardTitle => 'تجاهل ما كتبته؟';

  @override
  String get formDiscardBody => 'لم تُحفظ تعديلاتك بعد.';

  @override
  String get formDiscard => 'تجاهل';

  @override
  String get formKeep => 'متابعة التحرير';

  @override
  String get formRequired => 'الأساسية';

  @override
  String formMore(int n) {
    return 'تفاصيل إضافية ($n)';
  }

  @override
  String get approvalWaiting => 'بانتظار قرارك';

  @override
  String get approvalPath => 'مسار الطلب';

  @override
  String approvalRequested(String name) {
    return 'طلبه $name';
  }

  @override
  String get approvalSubmitted => 'قُدم الطلب';

  @override
  String get approvalDecision => 'القرار';

  @override
  String get approvalNoTurn => 'القرار ليس لك في هذا الطلب';

  @override
  String get filesOnRecord => 'على هذا السجل';

  @override
  String get filesDelete => 'حذف الملف';

  @override
  String get filesDeleteBody => 'يُحذف من السجل ولا يمكن تنزيله بعدها.';

  @override
  String get filesDeleted => 'حُذف الملف';

  @override
  String get filesOpenFailed => 'تعذر حفظ الملف';

  @override
  String get filesScanPending => 'قيد الفحص';

  @override
  String get filesInfected => 'محجوب: ملف مصاب';

  @override
  String get ticketsTitle => 'طلبات الدعم';

  @override
  String get ticketsEmpty => 'لا طلبات دعم بعد';

  @override
  String get ticketsNew => 'طلب جديد';

  @override
  String get ticketsSubject => 'الموضوع';

  @override
  String get ticketsBody => 'صف ما حدث';

  @override
  String get ticketsPriority => 'الأولوية';

  @override
  String get ticketsSent => 'وصل طلبك';

  @override
  String get ticketsReply => 'اكتب رداً…';

  @override
  String get ticketsDuplicate => 'لديك طلب مشابه مفتوح';

  @override
  String get ticketsSendAnyway => 'إرسال كطلب مختلف';

  @override
  String get sessionsOther => 'أجهزة أخرى';

  @override
  String get timeNow => 'الآن';

  @override
  String timeMinutes(int n) {
    return 'قبل $n د';
  }

  @override
  String timeHours(int n) {
    return 'قبل $n س';
  }

  @override
  String timeDays(int n) {
    return 'قبل $n ي';
  }

  @override
  String get launchPreparing => 'نجهز مساحتك';

  @override
  String get loginSubtitle => 'العمليات والأتمتة في مكان واحد';

  @override
  String get loginShowPassword => 'إظهار كلمة المرور';

  @override
  String domainItems(int n) {
    return '$n وجهة';
  }

  @override
  String get webOpen => 'يُفتح في المتصفح';

  @override
  String get flowsFailed14 => 'فشلت في 14 يوماً';

  @override
  String get securityScoreShort => 'من 100';

  @override
  String get securityBad => 'تحتاج إصلاحاً';

  @override
  String get securityWarn => 'للمتابعة';

  @override
  String get securityOk => 'سليمة';

  @override
  String agendaCount(int n) {
    return '$n موعد';
  }

  @override
  String get filesSaved => 'حُفظ الملف';

  @override
  String get messageYou => 'أنت';

  @override
  String inventoryProgress(int n, int m) {
    return 'عُثر على $n من $m';
  }

  @override
  String get inventoryLive => 'جلسة مفتوحة';

  @override
  String get inventoryItems => 'أصول الجلسة';

  @override
  String get inventoryScans => 'آخر المسحات';

  @override
  String get inventoryEnterCode => 'أدخل الرمز يدوياً';

  @override
  String get inventoryClosed => 'مغلقة';

  @override
  String get inventoryDone => 'طُوبقت الجلسة';

  @override
  String get askIncomplete => 'إجابة جزئية: بعض المصادر لم يكتمل';

  @override
  String askRows(int n) {
    return '$n سجل';
  }

  @override
  String get askHidden => 'أُخفيت هذه الإجابة لتغير صلاحياتك';

  @override
  String get savedOpen => 'فتح في مكانها';

  @override
  String get channelsRooms => 'الغرف';

  @override
  String get channelsGroups => 'المجموعات';

  @override
  String get channelsUnfavorite => 'إلغاء التثبيت';

  @override
  String get agendaPrevMonth => 'الشهر السابق';

  @override
  String get agendaNextMonth => 'الشهر التالي';

  @override
  String get agendaOverflow =>
      'في هذا الشهر أكثر مما يُعرض هنا؛ ضيّق المدى من الويب';

  @override
  String get reportsTotal => 'أُرسل';

  @override
  String get reportsPendingState => 'بانتظار المراجعة';

  @override
  String get reportsAcceptedState => 'مقبول';

  @override
  String get reportsReviseState => 'يحتاج تعديلاً';

  @override
  String get portalOpenTickets => 'طلباتي';

  @override
  String get scannerTorch => 'المصباح';

  @override
  String get listAsFace => 'بهيئتها';

  @override
  String get listAsRows => 'سطور';

  @override
  String get listEnd => 'هذا كل شيء';

  @override
  String get faceWhen => 'إذا';

  @override
  String get faceThen => 'فإن';

  @override
  String get faceTo => 'إلى';

  @override
  String get faceLow => 'بلغ حد إعادة الطلب';

  @override
  String get faceNoDate => 'بلا تاريخ';

  @override
  String faceOf(String total) {
    return 'من $total';
  }

  @override
  String get recordAbout => 'البيانات';

  @override
  String get recordLinks => 'مرتبط بـ';

  @override
  String get filesOpen => 'فتح الملف';

  @override
  String get commentsWriteFirst => 'ابدأ النقاش على هذا السجل';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get leaveDecide => 'قرار الإجازة';

  @override
  String get leaveNoTurn => 'القرار ليس لك في هذه الإجازة';

  @override
  String get quoteSent => 'أُرسل العرض';

  @override
  String get quoteEscalated => 'تجاوز حد الإرسال فأُحيل للاعتماد';

  @override
  String get quoteAccepted => 'سُجل قبول العرض';

  @override
  String get purchaseReceived => 'سُجل الاستلام';

  @override
  String custodyHeld(String name) {
    return 'العهدة لدى $name';
  }

  @override
  String get formNothing => 'لا تغييرات للحفظ';

  @override
  String get formSecretKeep => 'اتركه فارغاً لإبقاء القيمة الحالية';

  @override
  String formFix(int n) {
    return 'راجع $n حقول قبل الحفظ';
  }

  @override
  String get fieldTagsHint => 'اكتب الوسم ثم اضغط إدخال';

  @override
  String get fieldPick => 'اختر';

  @override
  String get fieldClear => 'مسح القيمة';

  @override
  String get approvalStampOk => 'معتمد';

  @override
  String get approvalStampNo => 'مرفوض';

  @override
  String get approvalReason => 'السبب';

  @override
  String get approvalDue => 'مطلوب قبل';

  @override
  String get approvalNote => 'ملاحظة القرار (اختياري)';

  @override
  String get approvalEditOp => 'يعدّل السجل عند الاعتماد';

  @override
  String get approvalDeleteOp => 'يحذف السجل عند الاعتماد';

  @override
  String approvalAbout(String type) {
    return 'طلب $type';
  }

  @override
  String get notifNeedsYou => 'تنتظر فعلاً منك';

  @override
  String get notifNew => 'غير مقروءة';

  @override
  String get notifEarlier => 'سبقت';

  @override
  String get notifAll => 'الكل';

  @override
  String notifUnread(int n) {
    return 'غير المقروء ($n)';
  }

  @override
  String get notifMute => 'كتم هذا النوع';

  @override
  String notifMuted(String name) {
    return 'كُتم: $name';
  }

  @override
  String get notifMarkRead => 'تعليم مقروءاً';

  @override
  String get notifPrefs => 'ما الذي يصلك';

  @override
  String get notifPrefsHint => 'المكتوم لا يصل، ويبقى السجل في مكانه.';

  @override
  String get notifNoTarget => 'إشعار للعلم، لا سجل يُفتح له';

  @override
  String get notifClear => 'لا جديد';

  @override
  String get workNow => 'الأقرب';

  @override
  String get accountAppearance => 'المظهر واللغة';

  @override
  String get accountTools => 'أدوات';

  @override
  String get accountLeave => 'الخروج';

  @override
  String get accountRole => 'الدور';

  @override
  String get sessionsThis => 'هذا الجهاز';

  @override
  String sessionsActiveNote(String when) {
    return 'آخر استخدام $when';
  }

  @override
  String get sessionsEnd => 'إنهاء';

  @override
  String get sessionsEndBody => 'يخرج هذا الجهاز من الحساب فوراً.';

  @override
  String get sessionsUnknown => 'جهاز غير معرّف';

  @override
  String get membersActive => 'لهم وصول';

  @override
  String get membersInvited => 'دعوات لم تُفعّل';

  @override
  String get membersSuspended => 'وصولهم مسحوب';

  @override
  String get membersEmpty => 'لا أعضاء لهذا العميل بعد';

  @override
  String get trackingIntro => 'موقعك يُشارك أثناء الجلسة فقط';

  @override
  String get trackingIntroBody =>
      'تبدأها أنت وتنهيها أنت، والمؤشر ظاهر ما دامت تعمل.';

  @override
  String get trackingPending => 'بانتظار الإرسال';

  @override
  String get trackingSentLabel => 'نقاط أُرسلت';

  @override
  String trackingSince(String time) {
    return 'بدأت $time';
  }

  @override
  String get activationStepCode => 'الرمز';

  @override
  String get activationStepPassword => 'كلمة المرور';

  @override
  String get activationStepDone => 'الدخول';

  @override
  String get portalDelivery => 'تسليم المشاريع';

  @override
  String get portalDueInvoices => 'فواتير مستحقة';

  @override
  String portalLaunch(String date) {
    return 'الإطلاق $date';
  }

  @override
  String portalLaunched(String date) {
    return 'أُطلق $date';
  }

  @override
  String get portalUnpaid => 'المتبقي';

  @override
  String get portalPaidAll => 'مدفوعة بالكامل';

  @override
  String portalInvoiceDue(String date) {
    return 'تستحق $date';
  }

  @override
  String get portalInvoicesEmpty => 'لا فواتير بعد';

  @override
  String get portalProjectsEmpty => 'لا مشاريع بعد';

  @override
  String get portalDocsEmpty => 'لم تُشارك معك وثائق بعد';

  @override
  String get portalChatsEmpty => 'لا محادثات بعد';

  @override
  String portalValid(String date) {
    return 'سارية حتى $date';
  }

  @override
  String portalExpired(String date) {
    return 'انتهت $date';
  }

  @override
  String get ticketsOpen => 'مفتوحة';

  @override
  String get ticketsClosed => 'أُغلقت';

  @override
  String get ticketsProject => 'المشروع';

  @override
  String get ticketsNoProject => 'بلا مشروع';

  @override
  String get ticketsClient => 'الجهة';

  @override
  String get ticketsOpenExisting => 'فتح الطلب القائم';

  @override
  String searchOpenIn(String name) {
    return 'في $name';
  }

  @override
  String get searchGo => 'انتقل إلى';

  @override
  String get searchCreate => 'أنشئ';

  @override
  String get ticketsReplies => 'الردود';

  @override
  String dateEnded(int n) {
    return 'انتهت قبل $n يوم';
  }

  @override
  String askRead(String label, int n) {
    return 'قرأ $label: $n سجل';
  }

  @override
  String get askYourData => 'بياناتك';

  @override
  String get askWriting => 'يحلل ما قرأه…';

  @override
  String get channelsRole => 'تغيير الدور';

  @override
  String channelsRoleOf(String name) {
    return 'دور $name';
  }

  @override
  String get channelsRoleOwner => 'مالك';

  @override
  String get channelsRoleModerator => 'مشرف';

  @override
  String get channelsRoleMember => 'عضو';

  @override
  String get channelsRoleGuest => 'ضيف';

  @override
  String get channelsRoleOwnerHint => 'يدير القناة وكل أعضائها';

  @override
  String get channelsRoleModeratorHint => 'يضيف الأعضاء والضيوف ويزيلهم';

  @override
  String get channelsRoleMemberHint => 'يقرأ ويكتب';

  @override
  String get channelsRoleGuestHint => 'يقرأ ولا يكتب';

  @override
  String get channelsRoleOwnerGrant =>
      'سيدير القناة وأعضاءها مثلك، ويمكنه تغيير دورك.';

  @override
  String get channelsRoleOwnerDrop => 'لن يملك إدارة القناة بعد هذا التغيير.';

  @override
  String get notificationChannelName => 'إشعارات لينوميا هب';

  @override
  String get notificationChannelDescription =>
      'الرسائل والاعتمادات والتنبيهات من مساحة عملك';

  @override
  String get pushPermissionDenied =>
      'مرفوضة — فعّل إذن الإشعارات من إعدادات الجهاز';

  @override
  String get pushAwaitingToken => 'مهيأة — بانتظار رمز الجهاز';

  @override
  String get pushBannerDefaultTitle => 'إشعار جديد';

  @override
  String get pushBannerOpen => 'فتح';

  @override
  String get pushTestReceived => 'وصل إشعار تجريبي من مركز منصة الجوال';

  @override
  String get notificationNoTarget => 'لا وجهة لهذا الإشعار';

  @override
  String get appVersionTitle => 'إصدار التطبيق';

  @override
  String get updateAvailableTitle => 'إصدار أحدث متاح';

  @override
  String get updateAvailableBody => 'التحديث اختياري الآن — افتح المتجر';

  @override
  String get supportTitle => 'الدعم';

  @override
  String get pinsTitle => 'المثبتات';

  @override
  String get pinsHint =>
      'ما تثبته هنا يظهر في الرئيسية على الجوال وفي شريطك على الويب.';

  @override
  String pinsCount(int count, int max) {
    return 'مثبت $count من $max';
  }

  @override
  String get pinsFilter => 'ابحث في الوجهات';

  @override
  String get pinsEdit => 'تعديل';

  @override
  String get accountAbout => 'التطبيق';

  @override
  String stateOfflineSyncedAt(String when) {
    return 'آخر مزامنة $when';
  }

  @override
  String trackingUnsentTitle(int count) {
    return 'نقاط لم تُرسل: $count';
  }

  @override
  String get trackingUnsentBody =>
      'تعذر الوصول إلى الخادم. الجمع متوقف، والنقاط باقية ما دام التطبيق مفتوحاً: أعد الإنهاء عند عودة الاتصال، أو أنهِ الآن دونها.';

  @override
  String get trackingEndWithout => 'الإنهاء دون إرسالها';

  @override
  String get trackingKeep => 'الاحتفاظ بها';

  @override
  String get trackingEnded => 'انتهت جلسة التتبع';

  @override
  String get trackingStopped => 'توقف الجمع، والجلسة لم تُغلق بعد';

  @override
  String get trackingClosed => 'أغلق الخادم الجلسة. ابدأ جلسة جديدة للمتابعة.';

  @override
  String get trackingNoSignal =>
      'تعذرت قراءة الموقع. تحقق من خدمة الموقع في الجهاز.';

  @override
  String get workdayCheckedNoLocation => 'سُجل بلا موقع: تعذرت قراءته';

  @override
  String get attendanceAlreadyIn => 'سُجل حضورك اليوم مسبقاً';

  @override
  String get attendanceOpenShift =>
      'لديك وردية مفتوحة من يوم سابق. سجل انصرافك منها أولاً.';

  @override
  String get attendanceNotIn => 'لم تسجل حضوراً بعد';

  @override
  String get attendanceAlreadyOut => 'سُجل انصرافك مسبقاً';

  @override
  String get attendanceConsentRequired => 'إرسال الموقع يتطلب موافقتك الصريحة';

  @override
  String get groupAddPeople => 'إضافة مشاركين';

  @override
  String get groupForkExplain =>
      'تُنشأ مجموعة جديدة بالأعضاء الحاليين والجدد بلا سجل سابق، وتبقى هذه المجموعة كما هي.';

  @override
  String get groupForkAction => 'إنشاء المجموعة';

  @override
  String get groupForked => 'أُنشئت المجموعة الجديدة';

  @override
  String get whyLeaveDecided => 'حُسم هذا الطلب';

  @override
  String get whyLeaveSelf => 'طلبك أنت: يقرره مديرك أو الموارد البشرية';

  @override
  String get whyLeaveNotDecider =>
      'يقرر هذا الطلب مدير الموظف أو الموارد البشرية';

  @override
  String get whyPaySettled => 'سُدد المبلغ كاملاً';

  @override
  String get whyPayDead => 'لا تُسجل دفعة على مستند ملغى أو مسودة';

  @override
  String get whyCustodyNotHeld => 'ليس في عهدة أحد الآن';

  @override
  String get salesTitle => 'مبيعات الشركة';

  @override
  String get salesAbout => 'ما الذي تغيّر ومن أين';

  @override
  String salesUp(String name) {
    return '$name زادت';
  }

  @override
  String salesDown(String name) {
    return '$name نقصت';
  }

  @override
  String salesFlat(String name) {
    return '$name كما كانت';
  }

  @override
  String salesUnknown(String name) {
    return '$name: المقارنة غير متاحة';
  }

  @override
  String get salesNow => 'هذه الفترة';

  @override
  String get salesBefore => 'فترة المقارنة';

  @override
  String salesFromTo(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get salesWhy => 'ما الذي صنع الفرق';

  @override
  String get salesNoGroups => 'لا تفصيل لهذه الفترة';

  @override
  String get salesCompany => 'الشركة';

  @override
  String get salesPeriod => 'الفترة';

  @override
  String get salesCompare => 'مقابل';

  @override
  String get salesMetric => 'المؤشر';

  @override
  String get salesSource => 'من أين هذا الرقم';

  @override
  String salesThrough(String at) {
    return 'اكتمل الاستيراد حتى $at';
  }

  @override
  String get salesDocs => 'المستندات خلف الرقم';

  @override
  String get salesDocsEmpty => 'لا مستندات في هذه الفترة';

  @override
  String get salesDocsTotal => 'المجموع من هذه المستندات';

  @override
  String get salesDocsNoRate => 'المجموع غير متاح: سعر صرف ناقص';

  @override
  String get salesRefund => 'مرتجع';

  @override
  String get salesTaskOpen => 'المتابعة جارية';

  @override
  String get salesTaskTaken => 'لهذه الشركة مهمة متابعة مفتوحة عند زميل لك';

  @override
  String get salesProposed => 'مهمة مقترحة تنتظر قرارك';

  @override
  String salesProposedNote(String from, String to) {
    return 'عن الفترة من $from إلى $to. لا تُنشأ حتى تعتمدها.';
  }

  @override
  String get salesOwnTask => 'تابِع هذا الانخفاض بمهمة';

  @override
  String get salesReview => 'راجعها واعتمدها';

  @override
  String get salesCreateTask => 'أنشئ المهمة';

  @override
  String get salesReject => 'ارفض الاقتراح';

  @override
  String get salesRejectWhy => 'سبب الرفض';

  @override
  String get salesRejected => 'رُفض الاقتراح، ولن يعود لهذا الانخفاض نفسه';

  @override
  String get salesTaskTitle => 'عنوان المهمة';

  @override
  String get salesTaskWho => 'المسؤول';

  @override
  String get salesTaskNobody => 'بلا مسؤول بعد';

  @override
  String salesTaskDue(String date) {
    return 'الموعد: $date';
  }

  @override
  String get salesTaskCreated => 'أُنشئت مهمة المتابعة';

  @override
  String get salesTaskExists => 'لهذا الانخفاض مهمة مفتوحة، وهذه هي';

  @override
  String get salesNone => 'لا أرقام مبيعات لحسابك';

  @override
  String get askFollowUp => 'راجع الأرقام وتابعها بمهمة';

  @override
  String get askOpenFigures => 'افتح الأرقام ومستنداتها';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يوماً',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get figuresSource => 'من أين هذه الأرقام';

  @override
  String get figuresNotThrough => 'لا يُعرف متى اكتمل آخر استيراد';

  @override
  String figuresAsOf(String day) {
    return 'آخر يوم مكتمل: $day';
  }

  @override
  String get figuresOneTask =>
      'تُنشأ مهمة واحدة لهذه الشركة، ورابطها يعود إلى هذه الأرقام.';

  @override
  String get figuresLastTask => 'المتابعة السابقة';

  @override
  String get figuresTaskExists => 'لهذه الشركة مهمة متابعة مفتوحة، وهذه هي';

  @override
  String booksHidden(String name) {
    return '$name: محجوب عنك';
  }

  @override
  String booksOverdueGross(String v) {
    return 'المتأخر $v قبل خصم ما لم يُطابق';
  }

  @override
  String get stockNoUnit => 'وحدة هذا الصنف لم يذكرها المصدر.';

  @override
  String customersSubscribed(int n) {
    return 'ومن طال صمته وله اشتراك جارٍ في أودو لا يُعد متوقفاً: $n.';
  }

  @override
  String get booksTitle => 'دفاتر الشركة';

  @override
  String get booksAbout => 'الربح، وما لنا وما علينا، والنقد';

  @override
  String get booksProfit => 'الربح في الدفاتر';

  @override
  String get booksLoss => 'خسارة في الدفاتر';

  @override
  String booksUnavailable(String name) {
    return '$name: غير متاح';
  }

  @override
  String booksNoCompare(String why) {
    return 'بلا مقارنة: $why';
  }

  @override
  String booksAgainst(String from, String to) {
    return 'مقابل $from إلى $to';
  }

  @override
  String booksWas(String v) {
    return 'كان $v';
  }

  @override
  String get booksIncome => 'إيراد الدفاتر';

  @override
  String get booksCost => 'تكلفة المبيعات';

  @override
  String get booksExpenses => 'المصروفات';

  @override
  String get booksNet => 'الربح';

  @override
  String get booksNetLoss => 'الخسارة';

  @override
  String get booksNoGross =>
      'لا تكلفة مبيعات مرحّلة في هذه الفترة، فلا يُحسب ربح إجمالي.';

  @override
  String get booksUs => 'لنا';

  @override
  String get booksThem => 'علينا';

  @override
  String get booksReceivable => 'المستحق لنا';

  @override
  String get booksPayable => 'المستحق علينا';

  @override
  String booksDayEnd(String day) {
    return 'في نهاية $day';
  }

  @override
  String booksOverdue(String v) {
    return 'المتأخر $v';
  }

  @override
  String booksUnapplied(String v) {
    return 'منها $v دفعات وإشعارات لم تُطابق بفواتيرها بعد.';
  }

  @override
  String booksLate(String days) {
    return 'متأخر منذ $days';
  }

  @override
  String get booksNotDue => 'لم يستحق بعد';

  @override
  String get booksCredit => 'دفعات لم تُطابق بعد';

  @override
  String booksAllParties(int n) {
    return 'كل الأطراف ($n)';
  }

  @override
  String booksOpenDocs(int n) {
    return 'افتح المستندات ($n)';
  }

  @override
  String get booksNamesHidden => 'أسماء الأطراف لا تظهر لحسابك.';

  @override
  String get booksNothingUs => 'لا شيء مستحق لنا في ذلك اليوم.';

  @override
  String get booksNothingThem => 'لا شيء مستحق علينا في ذلك اليوم.';

  @override
  String get booksNothingHere => 'لا شيء مفتوح بهذا الشرط في ذلك اليوم.';

  @override
  String get booksCash => 'النقد في الدفتر';

  @override
  String get booksReceipts => 'التحصيل من العملاء';

  @override
  String get booksStatements => 'القوائم';

  @override
  String get booksStProfit => 'قائمة الدخل';

  @override
  String get booksStBalance => 'الميزانية العمومية';

  @override
  String get booksStTrial => 'ميزان المراجعة';

  @override
  String get booksStCash => 'حركة النقد';

  @override
  String booksIn(String cur) {
    return 'المبالغ بـ$cur';
  }

  @override
  String get booksTrialEmpty => 'لا حساب عليه رصيد أو حركة حتى هذا اليوم.';

  @override
  String get booksLines => 'سطور الدفتر';

  @override
  String get booksLinesEmpty => 'لا سطور مرحّلة بهذه الشروط.';

  @override
  String booksFromStart(String to) {
    return 'من أول قيد حتى $to';
  }

  @override
  String get booksCashSides => 'الأطراف المقابلة لقيود النقد';

  @override
  String get booksDebit => 'مدين';

  @override
  String get booksCredit2 => 'دائن';

  @override
  String get booksDebitLessCredit => 'مدين ناقص دائن';

  @override
  String booksShown(String what) {
    return 'المعروض: $what';
  }

  @override
  String get booksShowAll => 'عرض الكل';

  @override
  String get booksParties => 'الأطراف';

  @override
  String get booksDocuments => 'المستندات';

  @override
  String get booksAll => 'الكل';

  @override
  String booksDue(String day) {
    return 'الاستحقاق $day';
  }

  @override
  String booksOf(String v) {
    return 'من أصل $v';
  }

  @override
  String get booksNegative => 'السالب دفعة أو إشعار لم يُطابق بفاتورته بعد.';

  @override
  String get booksReceiptsEmpty =>
      'لا دفعة من عميل في هذه الفترة. هذا صفر مقروء من المصدر.';

  @override
  String get booksUnclear => 'قد تكون تحويلاً داخلياً';

  @override
  String get booksSourceNote =>
      'القيود المرحّلة كما استُوردت من أودو للقراءة. لا يدخل فيها قيد مسجل في Hub.';

  @override
  String get stockTitle => 'ماذا سينفد ومتى';

  @override
  String get stockAbout => 'من مخزون أودو وأوامر بيعه وشرائه';

  @override
  String stockNeeds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صنف يحتاج قراراً',
      many: '$n صنفاً يحتاج قراراً',
      few: '$n أصناف تحتاج قراراً',
      two: 'صنفان يحتاجان قراراً',
      one: 'صنف واحد يحتاج قراراً',
      zero: 'لا صنف يحتاج قراراً الآن',
    );
    return '$_temp0';
  }

  @override
  String get stockQtyUnknown => 'الكميات غير معلومة';

  @override
  String stockRateUnknown(String why) {
    return 'معدل البيع غير معلوم: $why. المعروض الكميات وحدها.';
  }

  @override
  String stockOrdersUnknown(String why) {
    return 'ما طُلب من الموردين غير معلوم: $why. فلا تُقترح كمية، ولا يُحكم على صنف قد يكون توريده في الطريق.';
  }

  @override
  String get stockNone => 'لا أصناف مخزنية في المصدر لهذه الشركة.';

  @override
  String get stockNoneState => 'لا صنف في هذه الحال.';

  @override
  String stockNotJudged(int n) {
    return 'غير معلومة ولم يُحكم عليها: $n';
  }

  @override
  String get stockScale =>
      'الشريط أيام يكفيها المتاح، والعلامة مهلة طلب جديد، أو موعد التوريد القادم إن لم تُعلم. المقياس 60 يوماً.';

  @override
  String stockFree(String v) {
    return 'المتاح $v';
  }

  @override
  String stockRate(String v) {
    return 'يُباع $v كل يوم';
  }

  @override
  String stockComing(String v) {
    return 'في الطريق $v';
  }

  @override
  String stockComingOn(String v, String day) {
    return 'في الطريق $v تصل $day';
  }

  @override
  String stockComingLate(String v) {
    return 'في الطريق $v فات موعدها';
  }

  @override
  String stockClass(String c) {
    String _temp0 = intl.Intl.selectLogic(c, {
      'A': 'فئة أ',
      'B': 'فئة ب',
      'C': 'فئة ج',
      'other': 'بلا مساهمة',
    });
    return '$_temp0';
  }

  @override
  String get stockOut => 'لا رصيد';

  @override
  String get stockNoSales => 'لا بيع في 90 يوماً';

  @override
  String stockOrder(String v) {
    return 'اطلب نحو $v';
  }

  @override
  String get stockOwnTask => 'تابِع ما ينفد بمهمة';

  @override
  String get stockProposedNote =>
      'اقترحها راصد المخزون من الأصناف التي تنفد قبل توريدها. لا تُنشأ حتى تعتمدها.';

  @override
  String get stockRejected => 'رُفض الاقتراح، ولن يعود للأصناف نفسها';

  @override
  String get stockHow => 'كيف تُحسب';

  @override
  String get stockHowFree => 'المتاح: مجموع المواقع الداخلية ناقص المحجوز.';

  @override
  String get stockHowRate =>
      'البيع اليومي: كمية الأوامر المؤكدة في آخر 90 يوماً مكتملاً على أيامها. وأيام النفاد تُنزل المعدل عن الطلب الحقيقي.';

  @override
  String stockHowLead(String v) {
    return 'مهلة التوريد: من يوم الطلب إلى الموعد المخطط في ثلاثة أوامر وصلت كاملة، وإلا فمن الإعدادات: $v.';
  }

  @override
  String get stockLeadUnset => 'لم تُدخل';

  @override
  String stockHowSuggest(String safety, String order) {
    return 'الاقتراح: ما يكفي المهلة واحتياطاً $safety ومدة طلب $order، ناقص المتاح وما في الطريق. وما في الطريق توريد إن وصل قبل النفاد وكفى حتى نهاية المهلة. ولا يُنشأ من هنا أمر شراء.';
  }

  @override
  String stockUnclassified(int n) {
    return 'أصناف بيعت ولم يقل المصدر أهي مخزون، فهي خارج القائمة: $n';
  }

  @override
  String stockRunsOut(String day) {
    return 'ينفد نحو $day';
  }

  @override
  String get stockOutNow => 'لا رصيد متاحاً الآن';

  @override
  String get stockWhenUnknown => 'متى ينفد: غير معلوم';

  @override
  String get stockLasts => 'يكفيها المتاح';

  @override
  String stockGap(String days) {
    return '$days بلا رصيد قبل وصول التوريد';
  }

  @override
  String stockArrivesOn(String day) {
    return 'يصل التوريد $day';
  }

  @override
  String stockIfOrdered(String days) {
    return 'لو طُلب اليوم وصل بعد $days';
  }

  @override
  String stockSuggestWhy(String lead, String safety, String order) {
    return 'تكفي مهلة التوريد $lead واحتياطاً $safety ومدة طلب $order، بعد طرح المتاح وما في الطريق.';
  }

  @override
  String stockNoSuggest(String why) {
    return 'لا كمية مقترحة: $why.';
  }

  @override
  String get stockOnHand => 'في المواقع الداخلية';

  @override
  String get stockReserved => 'محجوز منها';

  @override
  String get stockAvailable => 'المتاح';

  @override
  String stockSold(String days) {
    return 'بيع في $days';
  }

  @override
  String get stockDaily => 'البيع اليومي';

  @override
  String get stockIncoming => 'طُلب ولم يصل';

  @override
  String get stockLead => 'مهلة التوريد المخططة';

  @override
  String stockLeadItem(int n) {
    return 'من أوامر شراء لهذا الصنف وصلت كاملة: $n';
  }

  @override
  String stockLeadVendor(int n) {
    return 'من أوامر شراء من مورده الأخير وصلت كاملة: $n';
  }

  @override
  String get stockLeadSetting => 'من الإعدادات';

  @override
  String get stockUnknown => 'غير معلوم';

  @override
  String get stockPurchases => 'أوامر الشراء التي لم تصل كاملة';

  @override
  String get stockPurchasesNone => 'لا أمر شراء مؤكداً ينتظر الوصول.';

  @override
  String stockDead(String v) {
    return 'منها $v فات موعدها بأكثر من 60 يوماً، فلا يُعوّل عليها في الحساب.';
  }

  @override
  String stockReceived(String a, String b) {
    return 'وصل $a من $b';
  }

  @override
  String stockPlanned(String day) {
    return 'الموعد $day';
  }

  @override
  String get stockNoPlan => 'بلا موعد';

  @override
  String get stockWhere => 'أين هو';

  @override
  String get stockWhereNone =>
      'لا رصيد له في أي موقع. وهو صنف مخزني، فرصيده صفر.';

  @override
  String get stockNoPlace => 'موقع بلا اسم';

  @override
  String stockHeld(String v) {
    return 'محجوز $v';
  }

  @override
  String get stockSalesDocs => 'أوامر البيع خلف هذا المعدل';

  @override
  String get customersTitle => 'عملاؤنا ومن نخسره';

  @override
  String get customersAbout => 'الشرائح ومن توقف عن الشراء';

  @override
  String get customersHidden =>
      'أسماء العملاء محجوبة عن حسابك، فتظهر هنا الأعداد والمجاميع وحدها.';

  @override
  String customersLapsed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عميل توقفوا عن الشراء بعد انتظام',
      many: '$n عميلاً توقفوا عن الشراء بعد انتظام',
      few: '$n عملاء توقفوا عن الشراء بعد انتظام',
      two: 'عميلان توقفا عن الشراء بعد انتظام',
      one: 'عميل واحد توقف عن الشراء بعد انتظام',
      zero: 'لم يتوقف أحد ممن يشترون بانتظام',
    );
    return '$_temp0';
  }

  @override
  String customersImportant(int n) {
    return 'منهم $n من الأكبر شراءً';
  }

  @override
  String get customersLapsedUnknown => 'من توقف عن الشراء: غير معلوم';

  @override
  String get customersRule =>
      'يُقاس كل عميل بإيقاعه: مضى على آخر أمر ثلاثة أضعاف فجوته المعتادة، وأسبوعان على الأقل، وأكثر من أطول انقطاع سابق له.';

  @override
  String customersBase(int r, int i) {
    return 'يشترون بانتظام في آخر سنتين: $r. وبلا إيقاع يُحكم به: $i.';
  }

  @override
  String customersEvery(String days) {
    return 'وكان كل $days';
  }

  @override
  String get customersSilentShort => 'بلا شراء';

  @override
  String get customersBig => 'من الأكبر شراءً';

  @override
  String customersBought(String v) {
    return 'اشترى $v في سنتين';
  }

  @override
  String get customersBars =>
      'الشريط أيام الصمت، والعلامة فجوته المعتادة. والتوقف لا يعني أن العميل رحل: قد يكون أمره لم يُؤكد بعد، أو اشترى عبر شركة أخرى.';

  @override
  String customersAllLapsed(int n) {
    return 'كل من توقف ($n)';
  }

  @override
  String get customersOwnTask => 'تابِع من توقف بمهمة';

  @override
  String get customersProposedNote =>
      'اقترحها راصد العملاء من الحالات المفتوحة. لا تُنشأ حتى تعتمدها.';

  @override
  String get customersRejected => 'رُفض الاقتراح، ولن يعود للحالات نفسها';

  @override
  String customersYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عميل اشتروا في السنة',
      many: '$n عميلاً اشتروا في السنة',
      few: '$n عملاء اشتروا في السنة',
      two: 'عميلان اشتريا في السنة',
      one: 'عميل واحد اشترى في السنة',
      zero: 'لم يشترِ أحد في السنة',
    );
    return '$_temp0';
  }

  @override
  String get customersSegUnknown => 'شرائح العملاء: غير متاحة';

  @override
  String get customersSegNone =>
      'لا أوامر بيع مؤكدة باسم عميل في السنة الماضية. هذا صفر مقروء من المصدر.';

  @override
  String customersSegNote(String from, String to, String v) {
    return 'من $from إلى $to، والمجموع $v قبل الضريبة. الشريط حصة الشريحة من المبيعات.';
  }

  @override
  String customersUnnamed(String v) {
    return 'منه $v بلا عميل مسجل.';
  }

  @override
  String customersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عميل',
      many: '$n عميلاً',
      few: '$n عملاء',
      two: 'عميلان',
      one: 'عميل واحد',
      zero: '0 عميل',
    );
    return '$_temp0';
  }

  @override
  String customersSegEmpty(String names) {
    return 'بلا عملاء الآن: $names';
  }

  @override
  String get customersSubsNote =>
      'ما يحسبه أودو شهرياً على الاشتراكات الجارية. ليس «الإيراد المتكرر» في Hub ولا يُجمع معه.';

  @override
  String customersUnpriced(int n) {
    return 'جارية بلا مبلغ في المصدر، خارج المجموع: $n';
  }

  @override
  String customersUndated(int n) {
    return 'أُغلقت بلا يوم نهاية في المصدر، فلا تدخل في «انتهت»: $n';
  }

  @override
  String get customersSourceNote =>
      'أوامر البيع المؤكدة كما استُوردت من أودو للقراءة، بلا ضريبة. لا يدخل فيها مستند مسجل في Hub.';

  @override
  String get customersSales => 'مبيعات الشركة بحسب العميل';

  @override
  String customersLast(String day) {
    return 'آخر أمر $day';
  }

  @override
  String customersOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أمر',
      many: '$n أمراً',
      few: '$n أوامر',
      two: 'أمران',
      one: 'أمر واحد',
      zero: '0 أمر',
    );
    return '$_temp0';
  }

  @override
  String get customersListEmpty => 'لا شيء في هذه القائمة الآن.';

  @override
  String subsStarts(String day) {
    return 'بدأ $day';
  }

  @override
  String subsEnds(String day) {
    return 'ينتهي $day';
  }

  @override
  String get subsNoEnd => 'بلا نهاية';

  @override
  String subsNext(String day) {
    return 'الفاتورة القادمة $day';
  }

  @override
  String get subsMonthly => 'شهرياً';

  @override
  String booksPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دفعة',
      many: '$n دفعة',
      few: '$n دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
      zero: 'لا دفعات',
    );
    return '$_temp0';
  }

  @override
  String booksDocsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مستند',
      many: '$n مستنداً',
      few: '$n مستندات',
      two: 'مستندان',
      one: 'مستند واحد',
      zero: 'بلا مستندات',
    );
    return '$_temp0';
  }

  @override
  String get wfTitle => 'الموظفون الرقميون';

  @override
  String get wfAbout => 'ما بيدهم الآن، وما ينتظر إنساناً، والإيقاف';

  @override
  String get wfIntro => 'يقرؤون ويكتبون مسودات، والقرار لإنسان.';

  @override
  String get wfDigital => 'موظف رقمي';

  @override
  String wfOffAll(String why) {
    return 'لا يعملون الآن: $why';
  }

  @override
  String wfOff(String why) {
    return 'لا يعمل الآن: $why';
  }

  @override
  String wfHeldCompany(String company) {
    return 'عمل الموظفين الرقميين في $company موقوف';
  }

  @override
  String get wfHeldAll => 'عمل كل الموظفين الرقميين موقوف';

  @override
  String get wfHeldOne => 'عمله موقوف';

  @override
  String wfHeldWide(String scope) {
    return 'الإيقاف يشمل: $scope';
  }

  @override
  String wfHeldBy(String by) {
    return 'بأمر $by';
  }

  @override
  String get wfLift => 'ارفع الإيقاف';

  @override
  String get wfLiftWhy => 'سبب رفع الإيقاف';

  @override
  String get wfLifted => 'رُفع الإيقاف';

  @override
  String get wfWaiting => 'ينتظر إنساناً';

  @override
  String get wfHiddenTask => 'مهمة لا تراها';

  @override
  String get wfCrew => 'من هم';

  @override
  String wfResponsible(String name) {
    return 'المسؤول: $name';
  }

  @override
  String get wfNoResponsible => 'لا مسؤول حتى تُعتمد شروطه';

  @override
  String get wfHeld => 'موقوف';

  @override
  String get wfIdle => 'لا يعمل الآن';

  @override
  String get wfNoWork => 'لا عمل بيده';

  @override
  String wfWaitingN(int n) {
    return 'ينتظر إنساناً: $n';
  }

  @override
  String get wfRetired => 'انتهى عملهم';

  @override
  String wfMonth(String v) {
    return '$v هذا الشهر';
  }

  @override
  String wfMonthOf(String v, String cap) {
    return '$v هذا الشهر من سقف $cap';
  }

  @override
  String wfUsd(String v) {
    return '$v دولار';
  }

  @override
  String wfUnknownCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نداء بكلفة غير معلومة',
      many: '$n نداءً بكلفة غير معلومة',
      few: '$n نداءات بكلفة غير معلومة',
      two: 'نداءان بكلفة غير معلومة',
      one: 'نداء واحد بكلفة غير معلومة',
      zero: 'لا نداء بكلفة غير معلومة',
    );
    return '$_temp0';
  }

  @override
  String get wfStop => 'أوقف عمله';

  @override
  String get wfStopWider => 'إيقاف أوسع';

  @override
  String wfStopTitle(String who) {
    return 'إيقاف $who';
  }

  @override
  String get wfStopWhy => 'سبب الإيقاف';

  @override
  String get wfStopNow => 'أوقف الآن';

  @override
  String get wfStopped => 'أُوقف العمل';

  @override
  String get wfEmpty => 'لا موظف رقمي تراه';

  @override
  String get wfEmptyHint =>
      'تُفعَّل القدرة لكل شركة من مركز القدرات، ثم تُكتب شروطهم في Hub على الويب.';

  @override
  String wfAt(String role, String company) {
    return '$role في $company';
  }

  @override
  String wfDraftTerms(int n) {
    return 'شروط تنتظر الاعتماد، النسخة $n';
  }

  @override
  String get wfDraftMine => 'القرار فيها لك. تُقرأ وتُعتمد في Hub على الويب.';

  @override
  String get wfDraftOther => 'تُعتمد في Hub على الويب، ولا يُعمل بها قبل ذلك.';

  @override
  String get wfWork => 'عمله';

  @override
  String get wfNoRuns => 'لم تُسند إليه مهمة بعد.';

  @override
  String wfRound(int n) {
    return 'الجولة $n';
  }

  @override
  String get wfByItself => 'بدأها بنفسه';

  @override
  String wfTerms(int n) {
    return 'شروطه السارية، النسخة $n';
  }

  @override
  String get wfTermsReads => 'ما يقرؤه';

  @override
  String get wfTermsLevel => 'مستوى الاستقلالية';

  @override
  String get wfTermsCadence => 'متى يبدأ بنفسه';

  @override
  String get wfTermsCap => 'سقف الكلفة';

  @override
  String wfTermsCaps(String run, String month) {
    return '$run للجولة، و$month للشهر';
  }

  @override
  String get wfTermsGuide => 'توجيهات';

  @override
  String wfTermsWritten(String by) {
    return 'كُتبت بيد $by';
  }

  @override
  String wfTermsApproved(String by, String day) {
    return 'اعتُمدت بيد $by في $day';
  }

  @override
  String get wfCost => 'كلفته';

  @override
  String wfCostTotal(String v) {
    return 'منذ بدأ: $v';
  }

  @override
  String get wfTaskTitle => 'عمل الموظف الرقمي';

  @override
  String get wfOpenTask => 'افتح المهمة';

  @override
  String wfAsked(String note) {
    return 'طُلب منه إصلاح: $note';
  }

  @override
  String get wfHiddenDraft =>
      'كتب مسودة من مصادر لا تراها أو لم تعد متاحة، فلا تُعرض لك.';

  @override
  String wfUntil(String day) {
    return 'الأرقام حتى $day';
  }

  @override
  String get wfSources => 'المصادر';

  @override
  String get wfNoSource => 'بلا مصدر';

  @override
  String get wfProposed => 'اقترح متابعة';

  @override
  String get wfProposedWeb => 'يُعتمد الاقتراح أو يُرفض في Hub على الويب.';

  @override
  String wfDecided(String name) {
    return 'بقرار $name';
  }

  @override
  String wfRoundCost(String v) {
    return 'كلفة الجولة $v';
  }

  @override
  String get wfAccept => 'اقبلها وأكمل المهمة';

  @override
  String get wfAcceptAsk => 'تقبل المسودة؟';

  @override
  String wfAcceptBody(String task) {
    return 'تكتمل بها المهمة «$task».';
  }

  @override
  String get wfAcceptDo => 'اقبلها';

  @override
  String get wfAccepted => 'قُبلت المسودة واكتملت المهمة';

  @override
  String get wfReturn => 'أعدها بسبب';

  @override
  String get wfReturnWhy => 'ما ينقصها؟';

  @override
  String get wfReturnDo => 'أعدها إليه';

  @override
  String get wfReturned => 'أُعيدت إليه، وتبدأ جولة جديدة';

  @override
  String get wfRestartWeb => 'تحتاج إنساناً: يُعاد تشغيلها في Hub على الويب.';

  @override
  String get wfEarlier => 'الجولات السابقة';

  @override
  String get wfNoRounds => 'لم تبدأ جولة بعد';

  @override
  String get wfNotDigital => 'هذه المهمة ليست عند موظف رقمي';

  @override
  String get planTitle => 'الخطة الاستراتيجية';

  @override
  String get planAbout => 'أين نحن منها اليوم، وما الذي تأخر، ومراجعتها';

  @override
  String get planAllCompanies => 'كل الشركات';

  @override
  String get planNone => 'لا خطة بعد';

  @override
  String get planWeb => 'تُكتب الخطة وتُعتمد في Hub على الويب.';

  @override
  String get planAll => 'الخطط';

  @override
  String get planOthers => 'مسودات وخطط انتهت';

  @override
  String planVersion(int n) {
    return 'النسخة $n';
  }

  @override
  String planOwner(String name) {
    return 'صاحبها $name';
  }

  @override
  String planGone(String n) {
    return 'مضى من المدة $n٪';
  }

  @override
  String get planAim => 'إلى أين';

  @override
  String get planDraft => 'هذه مسودة لم تُعتمد، وأرقامها من السجلات الآن.';

  @override
  String get planWaiting =>
      'هذه النسخة تنتظر الاعتماد، وأرقامها من السجلات الآن.';

  @override
  String get planEnded => 'انتهت هذه الخطة، وما فيها للقراءة.';

  @override
  String get planLate => 'ما الذي تأخر';

  @override
  String get planRest => 'بقية الخطة';

  @override
  String get planLines => 'ما في الخطة';

  @override
  String get planScale =>
      'الشريط ما تحقق، والعلامة ما كان يُنتظر لو مضى العمل بالتساوي.';

  @override
  String planPct(String n) {
    return 'تحقق $n٪';
  }

  @override
  String planPctExpected(String n, String m) {
    return 'تحقق $n٪، والمنتظر $m٪';
  }

  @override
  String planPct1(String n) {
    return '$n٪';
  }

  @override
  String planOf(String value, String target) {
    return '$value من $target';
  }

  @override
  String planDue(String day) {
    return 'موعده $day';
  }

  @override
  String planWasDue(String day) {
    return 'كان موعده $day';
  }

  @override
  String planStarts(String day) {
    return 'يبدأ $day';
  }

  @override
  String planSaid(String why) {
    return 'لماذا: $why';
  }

  @override
  String get planHow => 'كيف حُسب';

  @override
  String get planMeasured => 'مقيس';

  @override
  String get planByHand => 'كُتب باليد';

  @override
  String get planMixed => 'بعضه مقيس وبعضه كُتب باليد';

  @override
  String planChanged(String day) {
    return 'آخر تعديل $day';
  }

  @override
  String planAsOf(String day) {
    return 'حتى $day';
  }

  @override
  String planProject(String name) {
    return 'المشروع: $name';
  }

  @override
  String get planParts => 'النتائج التي يُحسب منها';

  @override
  String planPart(String value, String start, String target) {
    return '$value الآن، من $start إلى $target';
  }

  @override
  String get planPartNew => 'أُضيفت بعد الاعتماد، ولا تُحسب';

  @override
  String planPartWeight(String n) {
    return 'وزنها $n';
  }

  @override
  String get planOpenGoal => 'افتح الهدف';

  @override
  String get planOpenProject => 'افتح المشروع';

  @override
  String get planReviewDue => 'حان موعد المراجعة';

  @override
  String get planReviewStart => 'راجع الخطة';

  @override
  String get planReviewToday => 'سجّل مراجعة اليوم';

  @override
  String get planReviewNote => 'تُحفظ أرقام اليوم كما هي، وتبقى للمقارنة.';

  @override
  String planReviewWas(String day) {
    return 'كان موعدها $day.';
  }

  @override
  String planReviewNext(String day) {
    return 'المراجعة القادمة $day.';
  }

  @override
  String get planReviewNoDate => 'لم يُحدَّد موعد للمراجعة القادمة.';

  @override
  String get planReviews => 'المراجعات';

  @override
  String get planReviewsNone => 'لم تُراجَع بعد.';

  @override
  String get planReviewTitle => 'مراجعة الخطة';

  @override
  String planReviewOf(String day) {
    return 'مراجعة $day';
  }

  @override
  String get planReviewFixed => 'بأرقام ذلك اليوم، ولا تُعدَّل.';

  @override
  String get planWhy => 'لماذا تأخر؟';

  @override
  String get planWhyMissing => 'اكتب لماذا تأخر';

  @override
  String get planSummary => 'خلاصة المراجعة';

  @override
  String get planSummaryHint => 'ما خرجتم به، إن وُجد';

  @override
  String get planNextHead => 'المراجعة التالية';

  @override
  String planNextOn(String day) {
    return 'المراجعة التالية $day.';
  }

  @override
  String get planNextLater => 'اختر يوماً بعد اليوم.';

  @override
  String get planSetNext => 'حدد موعدها';

  @override
  String get planNoNext => 'بلا موعد';

  @override
  String get planSave => 'احفظ المراجعة';

  @override
  String get planSaved => 'حُفظت المراجعة';

  @override
  String get planMoved => 'تغيّرت أرقام الخطة. اكتب لماذا تأخر ما أُضيف.';

  @override
  String get planCannotReview => 'لا مراجعة تُسجَّل الآن.';

  @override
  String get planDecision => 'القرار';

  @override
  String get planNoDecision => 'لا قرار يظهر لك على هذه المراجعة.';

  @override
  String get planBuilt => 'على ماذا بُنيت';

  @override
  String planAnalysis(int n, int m) {
    return 'في التحليل $n من البنود، منها $m بدليل يمكن فتحه. الباقي رأي أو بلا دليل.';
  }

  @override
  String get planNoAnalysis => 'لم يُكتب تحليل بعد.';

  @override
  String get planAround => 'ما حولنا';

  @override
  String hoursN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعة',
      many: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '0 ساعة',
    );
    return '$_temp0';
  }

  @override
  String minutesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hoursMinutes(String h, String m) {
    return '$h و$m';
  }

  @override
  String get dutiesTitle => 'الامتثال والالتزامات';

  @override
  String get dutiesAbout => 'ما فات موعده، وما ينقصه دليل، والمخاطر';

  @override
  String get dutyTabWeek => 'هذا الأسبوع';

  @override
  String get dutyTabAll => 'الالتزامات';

  @override
  String get dutyTabRisks => 'المخاطر';

  @override
  String get dutyWeekHead => 'يحتاج قراراً هذا الأسبوع';

  @override
  String get dutyWeekClear => 'لا شيء متأخر ولا مستحق خلال أسبوع.';

  @override
  String get dutyWeekBlank => 'ولم يُسجَّل لهذه الشركة التزام ولا خطر بعد.';

  @override
  String get dutyIncomplete => 'ما لم يكتمل';

  @override
  String dutyAsk(String act) {
    return 'المطلوب: $act';
  }

  @override
  String dutyOwner(String name) {
    return 'المسؤول: $name';
  }

  @override
  String get dutyAll => 'الكل';

  @override
  String get dutyJudged =>
      'يحكم Hub بالحال من الدليل وسريانه والموعد، لا مما كُتب في السجل.';

  @override
  String get dutyNone => 'لا التزامات مسجَّلة لهذه الشركة.';

  @override
  String get dutyNoneHere => 'لا التزام في هذه الحال.';

  @override
  String dutyEvery(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $n شهر',
      many: 'كل $n شهراً',
      few: 'كل $n أشهر',
      two: 'كل شهرين',
      one: 'كل شهر',
    );
    return 'يتكرر $_temp0';
  }

  @override
  String get dutyWebOnly => 'إجراءات العمل والتقويم في Hub على الويب.';

  @override
  String get dutyOwnTask => 'تابِع ما يحتاج عملاً بمهمة';

  @override
  String get dutyProposedNote =>
      'اقترحها الراصد الصباحي مما في هذه الشاشة. لا تُنشأ حتى تعتمدها.';

  @override
  String get riskNone => 'لا خطر مفتوحاً مسجَّلاً لهذه الشركة.';

  @override
  String get riskExposure => 'التعرض المعروف';

  @override
  String riskNoAmount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خطر لا يُعرف مبلغها.',
      many: '$n خطراً لا يُعرف مبلغها.',
      few: '$n مخاطر لا يُعرف مبلغها.',
      two: 'خطران لا يُعرف مبلغهما.',
      one: 'خطر واحد لا يُعرف مبلغه.',
    );
    return '$_temp0';
  }

  @override
  String get riskApart => 'كل عملة وحدها، بلا تحويل.';

  @override
  String riskScore(int n, String band) {
    return '$n من 16، $band';
  }

  @override
  String get riskUnscored => 'لم يُقيَّم';

  @override
  String riskWeighed(String likelihood, String severity) {
    return 'الاحتمال $likelihood، والأثر $severity';
  }

  @override
  String get riskNoBasis => 'بلا بيان مصدره';

  @override
  String riskControls(String text) {
    return 'الضوابط: $text';
  }

  @override
  String riskReview(String day) {
    return 'مراجعته $day';
  }

  @override
  String riskReviewWas(String day) {
    return 'كانت مراجعته $day';
  }

  @override
  String riskShown(int n, int total) {
    return 'يظهر $n من $total، والأعلى درجة أولاً.';
  }

  @override
  String get dutyPageTitle => 'الدليل والحالة';

  @override
  String get riskPageTitle => 'ما يثبت معالجة الخطر';

  @override
  String get dutyImpact => 'ما يترتب على مخالفته';

  @override
  String dutySource(String text) {
    return 'مصدره $text';
  }

  @override
  String get proofHead => 'الأدلة';

  @override
  String get proofNone => 'لم يُسند إليه دليل بعد.';

  @override
  String get proofWithheld => 'وله دليل لا تسمح صلاحيتك بعرضه.';

  @override
  String proofDated(String day) {
    return 'مؤرخ $day';
  }

  @override
  String proofAdded(String day) {
    return 'أُسند $day';
  }

  @override
  String proofValid(String day) {
    return 'سارٍ حتى $day';
  }

  @override
  String get proofNoEnd => 'بلا تاريخ انتهاء';

  @override
  String get proofAdd => 'أسند دليلاً';

  @override
  String get proofOpenRecord => 'افتح السجل';

  @override
  String get proofWeb => 'سحب دليل، أو ربط سجل دليلاً، من Hub على الويب.';

  @override
  String get riskClosure => 'لا يُغلق خطر بلا دليل على أنه زال أو خفّ.';

  @override
  String get proofFormTitle => 'إسناد دليل';

  @override
  String get proofFile => 'الملف';

  @override
  String get proofFileOther => 'اختر غيره';

  @override
  String get proofFileMissing => 'اختر الملف أولاً';

  @override
  String get proofIssued => 'تاريخ الوثيقة';

  @override
  String get proofUntil => 'سارٍ حتى';

  @override
  String get proofDatesHint =>
      'اكتب أحدهما على الأقل: ملف بلا تاريخ لا يُعد دليلاً.';

  @override
  String get proofDateMissing => 'اختر تاريخ الوثيقة أو تاريخ انتهائها';

  @override
  String get proofIssuedLate => 'لا يكون بعد اليوم';

  @override
  String get proofUntilPast => 'انتهى سريانه، فلا يُحتسب دليلاً سارياً.';

  @override
  String get proofNextDue => 'الموعد القادم للالتزام';

  @override
  String get proofNextHint => 'إن جدّدته: ينتقل موعد الالتزام إلى هذا اليوم.';

  @override
  String get proofNextLater => 'يكون بعد اليوم';

  @override
  String get proofNote => 'ملاحظة';

  @override
  String get proofSend => 'أسند الملف';

  @override
  String get proofSaved => 'أُسند الملف دليلاً';

  @override
  String get proofNoAccess =>
      'تعذر فتحها. تحقق من إذن التطبيق في إعدادات الجهاز.';

  @override
  String get proofTooBig => 'الملف أكبر مما يُرفع دفعة واحدة. اختر نسخة أصغر.';

  @override
  String get proofCannot => 'إسناد الدليل ليس من صلاحيتك.';

  @override
  String get contTitle => 'خطط الاستمرارية';

  @override
  String get contAbout => 'ما يُفعل حين تتعطل خدمة، وآخر تمرين عليه';

  @override
  String get contNone => 'لا خطة استمرارية لهذه الشركة.';

  @override
  String get contWeb => 'تُكتب الخطة وتُعتمد في Hub على الويب.';

  @override
  String get contPlan => 'خطة الاستمرارية';

  @override
  String get contRto => 'زمن التعافي';

  @override
  String get contRpo => 'أقصى فقد للبيانات';

  @override
  String get contEvery => 'بين تمرين وآخر';

  @override
  String contNext(String day) {
    return 'التمرين القادم $day';
  }

  @override
  String contNextWas(String day) {
    return 'كان موعد تمرينها $day';
  }

  @override
  String contLast(String day, String outcome) {
    return 'آخر تمرين $day: $outcome';
  }

  @override
  String get contNever => 'لم تُتمرَّن بعد';

  @override
  String get contDeps => 'تعتمد على';

  @override
  String get contDepsNote =>
      'الشريط زمن تعافي كل اعتمادية، والعلامة زمن الخطة.';

  @override
  String get contSlower => 'أبطأ من الخطة';

  @override
  String get contDepNoTime => 'زمن تعافيها غير مكتوب';

  @override
  String contDepsHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'و$n لا تظهر لحسابك.',
      many: 'و$n لا تظهر لحسابك.',
      few: 'و$n لا تظهر لحسابك.',
      two: 'واثنتان لا تظهران لحسابك.',
      one: 'وواحدة لا تظهر لحسابك.',
    );
    return '$_temp0';
  }

  @override
  String get contDepsNone => 'لم يُربط بها شيء.';

  @override
  String contSlowerN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n اعتمادية أبطأ من الخطة',
      many: '$n اعتمادية أبطأ من الخطة',
      few: '$n اعتماديات أبطأ من الخطة',
      two: 'اعتماديتان أبطأ من الخطة',
      one: 'اعتمادية واحدة أبطأ من الخطة',
    );
    return '$_temp0';
  }

  @override
  String get contHidden => 'محجوب عنك';

  @override
  String get contExercises => 'التمارين';

  @override
  String contOnVersion(int n) {
    return 'على النسخة $n';
  }

  @override
  String contTook(String time) {
    return 'زمن العودة: $time';
  }

  @override
  String get contInTime => 'ضمن زمن الخطة';

  @override
  String get contOverTime => 'أبطأ من زمن الخطة';

  @override
  String contFound(String text) {
    return 'ما كشفه: $text';
  }

  @override
  String get contRecord => 'سجّل تمريناً';

  @override
  String get contDraft =>
      'لم تُعتمد بعد، فلا يُرجع إليها ولا يُسجَّل تمرين عليها.';

  @override
  String get exTitle => 'تسجيل تمرين';

  @override
  String get exDay => 'يوم التمرين';

  @override
  String get exKind => 'النوع';

  @override
  String get exOutcome => 'النتيجة';

  @override
  String get exKindMissing => 'اختر النوع';

  @override
  String get exOutcomeMissing => 'اختر النتيجة';

  @override
  String get exTook => 'بعد كم عاد العمل';

  @override
  String get exTookHint => 'اتركه فارغاً إن لم يُقس.';

  @override
  String get exHours => 'ساعات';

  @override
  String get exMinutes => 'دقائق';

  @override
  String get exTableNote => 'تمرين الطاولة لا يقيس زمن التعافي.';

  @override
  String get exFound => 'ما كشفه';

  @override
  String get exFoundMissing => 'اكتب ما الذي لم ينجح';

  @override
  String get exTask => 'افتح مهمة لما كشفه';

  @override
  String get exSave => 'سجّل النتيجة';

  @override
  String get exSaved => 'سُجّل التمرين';

  @override
  String get exSavedTask => 'سُجّل التمرين وفُتحت مهمة لما كشفه';

  @override
  String get exCannot => 'يسجّل التمرين من يملك تعديل الخطة، بعد اعتمادها.';

  @override
  String dutyNow(String state) {
    return 'حاله الآن: $state';
  }

  @override
  String contNow(String state) {
    return 'حالها الآن: $state';
  }

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يوماً',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'منذ $_temp0';
  }

  @override
  String get kindDuty => 'التزام';

  @override
  String get kindRisk => 'خطر';

  @override
  String get kindApproval => 'اعتماد';

  @override
  String get kindContract => 'عقد';

  @override
  String get contOwnTask => 'تابِع الخطط بمهمة';

  @override
  String get contVersion => 'النسخة المعتمدة';

  @override
  String get contUnwritten => 'غير مكتوب';

  @override
  String get exTaskDue => 'موعد المهمة';

  @override
  String riskNow(String score) {
    return 'درجته: $score';
  }

  @override
  String riskAmount(String why) {
    return 'مبلغه: $why';
  }

  @override
  String contRtoIs(String time) {
    return 'زمن التعافي: $time';
  }

  @override
  String get exFoundForTask => 'اكتب ما كشفه لتُفتح له مهمة';

  @override
  String get customersListUnknown => 'لا يُعرف من في هذه القائمة بعد';

  @override
  String get payBankDocument => 'المسجل على المستند';

  @override
  String get payBankNone => 'بلا حساب';

  @override
  String get payBankNoneHint => 'لا يتغير رصيد أي حساب';

  @override
  String get payBankHidden =>
      'حساب المستند لا يظهر لك. إن لم تختر غيره سُجّلت الدفعة عليه.';

  @override
  String get mfaNoPhone => 'ليس معي الهاتف';

  @override
  String get mfaUseApp => 'استعمال رمز التطبيق';

  @override
  String get mfaRecovery => 'رمز استرداد من قائمتك';

  @override
  String get mfaRecoveryHint =>
      'أدخل رمزاً من رموز الاسترداد التي حفظتها. كل رمز يعمل مرة واحدة.';

  @override
  String get mfaRecoveryShort => 'الرمز عشر خانات';

  @override
  String get mfaRecoveryBad =>
      'هذا الرمز غير صحيح أو استُعمل من قبل. جرّب رمزاً آخر من قائمتك.';

  @override
  String get mfaRecoverySubmit => 'دخول برمز الاسترداد';

  @override
  String approvalTabQueue(int n) {
    return 'بانتظار قراري $n';
  }

  @override
  String approvalTabMine(int n) {
    return 'طلباتي $n';
  }

  @override
  String get approvalMineEmpty => 'لا طلب لك ينتظر قراراً';

  @override
  String approvalTurnAt(String who) {
    return 'الدور عند $who';
  }

  @override
  String approvalExpires(String date) {
    return 'ينتهي في $date إن لم يُحسم';
  }

  @override
  String approvalInsteadTitle(String who) {
    return 'توافق مكان $who؟';
  }

  @override
  String get approvalInsteadBody =>
      'الدور ليس دورك. تُسجل موافقتك باسمك في هذه الخطوة، وينتقل الطلب إلى من يليها.';

  @override
  String get approvalInsteadAction => 'وافق على هذه الخطوة';

  @override
  String approvalInsteadOf(String who) {
    return 'الدور عند $who. موافقتك هنا تأخذ هذه الخطوة.';
  }

  @override
  String get approvalWithdraw => 'سحب الطلب';

  @override
  String get approvalWithdrawNote => 'ملاحظة (اختياري)';

  @override
  String get approvalWithdrawn => 'سُحب الطلب، ولن يُنفذ منه شيء';

  @override
  String get approvalTakeBackStep => 'استرجاع موافقتي';

  @override
  String get approvalTakeBack => 'استرجاع القرار';

  @override
  String get approvalTakeBackWhy => 'سبب الاسترجاع';

  @override
  String get approvalTakenBack => 'عاد الطلب ينتظر القرار';

  @override
  String approvalStepTaken(String who) {
    return 'وافقت على خطوتك، وينتظر $who';
  }

  @override
  String get approvalStepTakenOn => 'وافقت على خطوتك، وينتظر الطلب من بعدك';

  @override
  String get approvalClosedWithdrawn => 'مسحوب';

  @override
  String get approvalClosedReplaced => 'حل محله أحدث';

  @override
  String get approvalClosedExpired => 'انتهت مهلته';

  @override
  String get approvalNewer => 'فتح الطلب الأحدث';

  @override
  String get approvalChanges => 'ما سيتغير';

  @override
  String get approvalNow => 'الآن';

  @override
  String get approvalAfter => 'يصير';

  @override
  String approvalHiddenChanges(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n حقل آخر لا يظهر لك',
      many: '$n حقلاً آخر لا يظهر لك',
      few: '$n حقول أخرى لا تظهر لك',
      two: 'حقلان آخران لا يظهران لك',
      one: 'حقل آخر لا يظهر لك',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get approvalChain => 'الموافقون بالترتيب';

  @override
  String get approvalStepYou => 'أنت';

  @override
  String get approvalStepDone => 'وافق';

  @override
  String approvalStepBy(String who) {
    return 'الموافقة من $who';
  }

  @override
  String get approvalStepNow => 'الدور هنا';

  @override
  String get approvalStepUnable => 'الدور هنا، ولا يملك هذا الحساب القرار الآن';

  @override
  String get approvalStepWait => 'لم يحن الدور بعد';

  @override
  String get approvalStepNo => 'رُفض هنا';

  @override
  String approvalStepNoBy(String who) {
    return 'رفضه $who';
  }

  @override
  String get approvalStepClosed => 'أُغلق الطلب عند هذه الخطوة';

  @override
  String get approvalHistory => 'سيرة الطلب';

  @override
  String approvalHistoryAll(int n) {
    return 'عرض السيرة كاملة ($n)';
  }

  @override
  String get notifEscalated => 'صعد إليك';

  @override
  String get notifResolved => 'زال سبب هذا التنبيه.';

  @override
  String notifFollowedBy(String who, String when) {
    return 'يتابعه $who، $when.';
  }

  @override
  String get notifFollowerGone => 'حساب لم يعد موجوداً';

  @override
  String get notifFollowHint =>
      'لم يتابعه أحد بعد. إن تابعته لم يصعد إلى من فوقك.';

  @override
  String get notifFollow => 'أتابعه';

  @override
  String get approvalAmountHidden => 'المبلغ لا يظهر لك';

  @override
  String get approvalMasked => 'حقول في هذا الطلب لا تظهر لك';

  @override
  String get loginMustChange =>
      'دخلت بكلمة مرور مؤقتة. غيّرها أولاً من Hub على الويب، ثم ادخل هنا بالجديدة.';

  @override
  String get loginMust2fa =>
      'حسابك صاحب صلاحيات حساسة، والمنشأة تشترط له التحقق بخطوتين. فعّله من Hub على الويب، ثم ادخل هنا.';

  @override
  String get loginOpenWeb => 'افتح Hub على الويب';

  @override
  String mfaRecoveryLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقي لك $n رمز استرداد.',
      few: 'بقي لك $n رموز استرداد.',
      two: 'بقي لك رمزا استرداد.',
      one: 'بقي لك رمز استرداد واحد. أنشئ قائمة جديدة من Hub على الويب.',
      zero: 'كان هذا آخر رمز استرداد لديك. أنشئ قائمة جديدة من Hub على الويب قبل خروجك التالي.',
    );
    return '$_temp0';
  }

  @override
  String sessionsApp(String v) {
    return 'التطبيق $v';
  }

  @override
  String sessionsIp(String ip) {
    return 'العنوان $ip';
  }

  @override
  String sessionsOpened(String when) {
    return 'فُتحت $when';
  }

  @override
  String get sessionsWebNote =>
      'هذه هواتفك وحدها. المتصفحات المفتوحة بحسابك تراها من صفحة الأمان في Hub على الويب.';

  @override
  String get outTitle => 'إلى أين نتجه';

  @override
  String get outAbout => 'هل نصل، ومتى يضيق النقد، وماذا نفعل';

  @override
  String get outBasis => 'الرقم';

  @override
  String get outReach => 'هل نصل؟';

  @override
  String outYear(String label, String month) {
    return '$label، سنة تبدأ $month';
  }

  @override
  String get outYearEnd => 'نتوقع نهاية السنة';

  @override
  String get outYearEnded => 'انتهت السنة على';

  @override
  String outBetween(String low, String high) {
    return 'بين $low و$high';
  }

  @override
  String outTo(String low, String high) {
    return '$low إلى $high';
  }

  @override
  String outNoRange(int n) {
    return 'بلا مدى: المحاولات على هذا البعد $n، ولا تكفي لقياسه';
  }

  @override
  String get outNoRangePlain => 'بلا مدى';

  @override
  String outNoForecast(String why) {
    return 'لا توقع: $why';
  }

  @override
  String get outBudget => 'الموازنة';

  @override
  String outSoFar(String month) {
    return 'حتى نهاية $month';
  }

  @override
  String get outOn => 'على الموازنة';

  @override
  String get outBetter => 'أفضل منها';

  @override
  String get outWorse => 'أسوأ منها';

  @override
  String get outLeft => 'المتبقي';

  @override
  String get outSpent => 'استُنفدت قبل نهاية السنة';

  @override
  String get outReached => 'بلغناها قبل نهاية السنة';

  @override
  String outInDays(String days) {
    return 'في $days';
  }

  @override
  String get outPerMonth => 'في الشهر';

  @override
  String outMonthly(String amount, String days) {
    return '$amount في الشهر، والباقي $days';
  }

  @override
  String get outParts => 'مم الفرق عن الموازنة';

  @override
  String get outPartQty => 'من الكمية';

  @override
  String outPartUnits(String n, String planned) {
    return '$n قطعة مقابل $planned';
  }

  @override
  String get outPartPrice => 'من متوسط السعر';

  @override
  String get outPartPriceNote => 'السعر نفسه أو مزيج الأصناف';

  @override
  String get outPartRest => 'من السعر ومما بيع بلا قطع';

  @override
  String outPartOther(String amount) {
    return 'ومنه إيراد بلا قطع، كالتوصيل والخدمات: $amount. ولا يُفصل عن السعر.';
  }

  @override
  String outChartSay(String label) {
    return 'مجموع $label منذ أول السنة شهراً بشهر.';
  }

  @override
  String get outDone => 'ما حصل، مجموعاً منذ أول السنة';

  @override
  String get outAhead => 'ما نتوقعه';

  @override
  String get outRangeKey => 'المدى: يسع 8 من كل 10 أخطاء وقعنا فيها من قبل';

  @override
  String get outMonthsTable => 'الأرقام شهراً بشهر';

  @override
  String get outMonth => 'الشهر';

  @override
  String get outActual => 'ما حصل';

  @override
  String get outRangeCol => 'المدى';

  @override
  String get outPartial => 'لم يكتمل';

  @override
  String get outUnknown => 'غير معروف';

  @override
  String get outHow => 'كيف توقعناه، وكم أخطأنا من قبل';

  @override
  String outTurn(int n, String off) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شهراً',
      few: '$n أشهر',
      two: 'شهرين',
      one: 'شهر',
    );
    return 'في آخر $_temp0 ابتعد الواقع عن التوقع $off، أكثر مما اعتيد، فمُدّ المدى.';
  }

  @override
  String outLeanMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شهراً متتابعاً',
      few: '$n أشهر متتابعة',
      two: 'شهرين متتابعين',
      one: 'شهراً',
    );
    return 'زاد الواقع على التوقع $_temp0.';
  }

  @override
  String outLeanLess(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شهراً متتابعاً',
      few: '$n أشهر متتابعة',
      two: 'شهرين متتابعين',
      one: 'شهراً',
    );
    return 'نقص الواقع عن التوقع $_temp0.';
  }

  @override
  String get outSaid => 'قلنا';

  @override
  String get outWas => 'وكان';

  @override
  String get outCash => 'متى يضيق النقد؟';

  @override
  String get outCashUnknown => 'النقد القادم';

  @override
  String outWeeks(String day) {
    return '13 أسبوعاً بعد $day';
  }

  @override
  String outLowest(String day) {
    return 'أدنى نقطة، يوم $day';
  }

  @override
  String get outLowestPoint => 'أدنى نقطة للنقد';

  @override
  String outOpening(String day) {
    return 'نقد الدفاتر في $day';
  }

  @override
  String get outAfterWeeks => 'بعد 13 أسبوعاً';

  @override
  String get outFloor => 'الحد';

  @override
  String get outUnset => 'لم يُكتب';

  @override
  String get outFloorZero => 'فالقياس على الصفر';

  @override
  String outRecordedOnly(String why) {
    return 'المرسوم مما هو مسجل وحده، بلا مبيعات قادمة ولا تكلفتها: $why';
  }

  @override
  String get outCashSay =>
      'النقد أسبوعاً بأسبوع فيما مضى، ويوماً بيوم فيما يأتي.';

  @override
  String get outCashDone => 'نقد الدفاتر';

  @override
  String get outRecorded => 'مما هو مسجل وحده';

  @override
  String get outCashRange =>
      'المدى: تحصيل أسرع أو أبطأ مما اعتدناه، ومبيعات في حدي توقعها';

  @override
  String get outCashRangeRecorded => 'المدى: تحصيل أسرع أو أبطأ مما اعتدناه';

  @override
  String get outWeekTable => 'الرصيد أسبوعاً بأسبوع';

  @override
  String get outWeek => 'الأسبوع، حتى';

  @override
  String get outWeekLowest => 'أدنى يوم فيه';

  @override
  String get outWeekEnd => 'المتوقع في آخره';

  @override
  String get outWeekEndRecorded => 'من المسجل وحده في آخره';

  @override
  String get outFlowTable => 'ما يدخل وما يخرج كل أسبوع';

  @override
  String outExpectedOf(String label) {
    return '$label (متوقع)';
  }

  @override
  String get outFrom => 'من أين كل رقم';

  @override
  String get outItems => 'التزامات في Hub';

  @override
  String get outItemPast => 'مضى موعده، فحُسب في أول يوم';

  @override
  String get outSame => 'وصل إلى الدفاتر، فحُسب منها وحدها';

  @override
  String get outSameNote => 'يُعرف بمبلغه وقرب موعده لا باسم المورّد.';

  @override
  String get outTwice => 'مكتوب في وحدتين، فحُسب مرة';

  @override
  String get outDo => 'ماذا أفعل؟';

  @override
  String outDoShort(String amount, String day) {
    return 'ينقص $amount عند أدنى نقطة، يوم $day';
  }

  @override
  String outDoShortNote(String later, String bills) {
    return 'على العملاء $later لا ننتظرها إلا بعد أسبوع الضيق، وللمورّدين $bills تُدفع قبله أو فيه.';
  }

  @override
  String outDoStuck(String amount) {
    return 'على العملاء $amount لا نعوّل عليها';
  }

  @override
  String get outDoStuckLate => 'تأخرت أكثر من كل ما سُدد من قبل. افتح أقدمها.';

  @override
  String get outDoStuckUnmeasured =>
      'فات موعدها، ولا تكفي الفواتير المسددة لنعرف متى تُدفع. افتح أقدمها.';

  @override
  String outDoPace(String amount, String when) {
    return 'يلزم $amount $when لنبلغ الموازنة';
  }

  @override
  String outDoPaceExpense(String amount, String when) {
    return 'لا يزيد المصروف على $amount $when لنبقى ضمن الموازنة';
  }

  @override
  String outDaysLeft(String days) {
    return 'والباقي من السنة $days';
  }

  @override
  String get outDoNoFloor => 'لم يُكتب حد للنقد';

  @override
  String get outDoNoFloorNote =>
      'يكتبه المالك من Hub على الويب. وإلى أن يُكتب فالقياس على الصفر.';

  @override
  String get outDoGaps => 'التزامات لا يُعرف مبلغها';

  @override
  String get outDoGapsNote =>
      'مذكورة تحت رسم النقد. أكملها في سجلاتها فيدخل مبلغها.';

  @override
  String get outDoNoBudget => 'لا موازنة معتمدة لهذا الرقم';

  @override
  String get outDoNoBudgetNote =>
      'بلا موازنة نعرف إلى أين نتجه لا هل نصل. تُكتب من Hub على الويب.';

  @override
  String get outTry => 'جرّب: ماذا لو؟';

  @override
  String get outTryNote => 'حساب فقط. لا يتغير سجل في Hub ولا في أودو.';

  @override
  String get outLeverSales => 'كمية المبيعات (%)';

  @override
  String get outLeverPrice => 'السعر (%)';

  @override
  String get outLeverDelay => 'يتأخر التحصيل (يوم)';

  @override
  String outLeverExpense(String currency) {
    return 'مصروف جديد ($currency)';
  }

  @override
  String get outLeverOnce => 'مرة واحدة، لا كل شهر';

  @override
  String get outTryGo => 'احسب التجربة';

  @override
  String get outTryBack => 'عُد إلى الأصل';

  @override
  String outTryFailed(String why) {
    return 'لم تُحسب التجربة: $why';
  }

  @override
  String outIf(String words) {
    return 'لو: $words';
  }

  @override
  String get outNow => 'الآن';

  @override
  String get outThen => 'بعد التجربة';

  @override
  String outYearEndOf(String label) {
    return '$label في نهاية السنة';
  }

  @override
  String get outFall => 'ينزل عن الحد';

  @override
  String outFallWeek(int n) {
    return 'الأسبوع $n';
  }

  @override
  String outFallMay(int n) {
    return 'قد ينزل في الأسبوع $n';
  }

  @override
  String get outFallNone => 'لا ينزل';

  @override
  String get outOwnCash => 'تابع تدبير النقد بمهمة';

  @override
  String get outOwnBudget => 'تابع الموازنة بمهمة';

  @override
  String get outProposedCash =>
      'اقترحها راصد النقد حين توقع أن ينزل عن الحد. لا تُنشأ حتى تعتمدها.';

  @override
  String get outProposedBudget =>
      'اقترحها راصد الموازنة حين تجاوزها المصروف أو توقع تجاوزها. لا تُنشأ حتى تعتمدها.';

  @override
  String get outRejected => 'رُفض الاقتراح، ولا يعود للحال نفسها.';

  @override
  String outAsOf(String day) {
    return 'آخر يوم مكتمل $day. وما بعده توقع لا قياس.';
  }

  @override
  String outBooksAsOf(String day) {
    return 'والدفاتر حتى $day.';
  }

  @override
  String get repTitle => 'مركز التقارير';

  @override
  String get repAbout => 'أرقام الشركة بسؤالها ورسمها';

  @override
  String get repOne => 'تقرير';

  @override
  String get repAsk => 'اسأل بكلماتك: من لم يسدد لنا؟';

  @override
  String get repClear => 'امسح البحث';

  @override
  String get repSaved => 'تقاريري المحفوظة';

  @override
  String get repReceived => 'يصلني من زملائي';

  @override
  String repFrom(String who) {
    return 'من $who';
  }

  @override
  String get repNone => 'لا تقارير تفتح لحسابك.';

  @override
  String get repNoMatch => 'لا تقرير يجيب هذا السؤال. جرّب كلمات أخرى.';

  @override
  String get repClosest => 'الأقرب إلى سؤالك';

  @override
  String get repOther => 'تقارير أخرى';

  @override
  String get repOnWeb => 'يُفتح على الويب';

  @override
  String get repShut => 'لم يعد يفتح لحسابك';

  @override
  String repSends(String when) {
    return 'يُرسل $when';
  }

  @override
  String get repPaused => 'إرساله موقوف';

  @override
  String get repLastFailed => 'تعذّر إرساله آخر مرة';

  @override
  String get repWaiting => 'ينتظر اكتمال مصدره ثم يُرسل';

  @override
  String get repOwnerLost => 'توقف إرساله: لم يعد يفتح لصاحبه';

  @override
  String repBadPeriod(String why) {
    return 'تعذرت قراءة الفترة: $why. المعروض الشهر حتى أمس.';
  }

  @override
  String get repDetail => 'التفصيل';

  @override
  String get repEmpty => 'لا صفوف في هذه الاختيارات. هذا فراغ مقروء من المصدر.';

  @override
  String repSource(String name) {
    return 'المصدر: $name، مستوردة للقراءة. ولا تُجمع مع سجلات Hub.';
  }

  @override
  String get repSaveOnWeb =>
      'حفظ التقرير وجدولته وتنزيله CSV من Hub على الويب.';

  @override
  String get repOpen => 'افتح شاشته';

  @override
  String get repOpenWeb => 'افتح شاشته على الويب';

  @override
  String get repMonth => 'هذا الشهر حتى أمس';

  @override
  String get repLastMonth => 'الشهر الماضي كاملاً';

  @override
  String get repDays30 => 'آخر 30 يوماً';

  @override
  String get repQuarter => 'هذا الربع حتى أمس';

  @override
  String get repYear => 'هذه السنة حتى أمس';

  @override
  String get repCustom => 'فترة أحددها';

  @override
  String get repPrevious => 'الفترة السابقة';

  @override
  String get repLastYear => 'نفس الفترة من العام الماضي';

  @override
  String get repBy => 'بحسب';

  @override
  String get repByProduct => 'المنتج';

  @override
  String get repByChannel => 'القناة';

  @override
  String get repByCustomer => 'العميل';

  @override
  String get repState => 'الحال';

  @override
  String get repNeeds => 'يحتاج قراراً';

  @override
  String get repOut => 'نفد';

  @override
  String get repShort => 'ينفد قبل وصول التوريد';

  @override
  String get repReorder => 'حان طلبه';

  @override
  String get repEnough => 'يكفي';

  @override
  String get repIdle => 'لا بيع حديثاً';

  @override
  String get repStateUnknown => 'غير معلوم';

  @override
  String get repAll => 'كل الأصناف';

  @override
  String repNoCompare(String why) {
    return 'بلا مقارنة: $why';
  }

  @override
  String get repUp => 'زاد';

  @override
  String get repDown => 'نقص';

  @override
  String get repFlat => 'لم يتغير';

  @override
  String repWas(String amount) {
    return 'وكان $amount';
  }

  @override
  String get repIncomplete =>
      'مصدر هذه الفترة لم يصل كاملاً بعد، فلا تعتمد الرقم نهائياً.';

  @override
  String repTotal(String amount) {
    return 'المجموع $amount.';
  }

  @override
  String repIn(String currency) {
    return 'المبالغ بـ$currency.';
  }

  @override
  String get repUnknown => 'غير معلوم';

  @override
  String get repParts => 'الأجزاء جدولاً';

  @override
  String get repCameFrom => 'من أين جاء';

  @override
  String get repWentTo => 'أين ذهب';

  @override
  String repMain(String column) {
    return 'الرقم بجانب كل سطر: $column';
  }

  @override
  String get repSavedFailed =>
      'تعذرت قراءة تقاريرك المحفوظة الآن. اسحب للتحديث.';

  @override
  String get wfDraftWait => 'تنتظر من يعتمدها، ولا يُعمل بها قبل ذلك.';

  @override
  String get wfApprove => 'اعتماد الشروط';

  @override
  String wfApproveAsk(int n) {
    return 'اعتماد النسخة $n؟';
  }

  @override
  String wfApproveBody(String name) {
    return 'يعمل بها «$name» من الآن بدل ما قبلها.';
  }

  @override
  String get wfApproved => 'اعتُمدت الشروط';

  @override
  String get wfRefuse => 'رفض الشروط';

  @override
  String get wfRefuseWhy => 'سبب الرفض';

  @override
  String get wfRefuseDo => 'رفض';

  @override
  String get wfRefused => 'رُفضت الشروط';

  @override
  String get wfTermsWho => 'المسؤول عنه';

  @override
  String get wfGive => 'أسند إليه عملاً';

  @override
  String get wfGiveDo => 'إسناد';

  @override
  String get wfGiven => 'أُسند العمل';

  @override
  String get wfGiveTitle => 'المطلوب';

  @override
  String get wfGiveWhat => 'التفصيل';

  @override
  String get wfGiveDue => 'الموعد';

  @override
  String get wfGiveProject => 'المشروع';

  @override
  String get wfGiveProjectMaybe => 'المشروع، إن وُجد';

  @override
  String get wfGiveNoProjects =>
      'لا مشروع في شركته تراه، والإسناد يحتاج واحداً.';

  @override
  String get wfHand => 'أسندها إلى موظف رقمي';

  @override
  String get wfTake => 'اسحبها منه';

  @override
  String get wfTakeAsk => 'سحب المهمة من الموظف الرقمي؟';

  @override
  String get wfTakeBody => 'تعود المهمة بلا مسؤول، وتنتهي جولته المفتوحة.';

  @override
  String get wfTaken => 'سُحبت المهمة';

  @override
  String get wfAgain => 'أعد تشغيلها';

  @override
  String get wfAgainDone => 'عادت إلى الصف';

  @override
  String get wfDigitalHidden =>
      'مسؤول هذه المهمة محجوب عن دورك، فلا يُقال من يعملها.';

  @override
  String get wfFollowAsk => 'فتح مهمة بهذه المتابعة؟';

  @override
  String get wfFollowDo => 'افتح مهمتها';

  @override
  String get wfFollowDone => 'فُتحت المهمة باسمك';

  @override
  String get wfFollowNo => 'رفض المتابعة';

  @override
  String get wfFollowNoDone => 'رُفضت المتابعة';

  @override
  String get kpiRuleFirst => 'لم تتغير قاعدته منذ بُني المؤشر';

  @override
  String kpiRule(int n, String day) {
    return 'القاعدة رقم $n، منذ $day';
  }

  @override
  String kpiSourceShut(String name) {
    return 'المصدر: $name، ولا يفتح لحسابك';
  }

  @override
  String planEndedWhy(String why) {
    return 'السبب: $why';
  }

  @override
  String get planDecisionGone => 'حُذف القرار الذي سُجل لهذه المراجعة.';

  @override
  String get planDecisionHidden => 'لهذه المراجعة قرار لا يظهر لحسابك.';

  @override
  String get planDecisionNone => 'لم يُسجل قرار لهذه المراجعة.';

  @override
  String get planVersions => 'نسخ الخطة';

  @override
  String get planVersionDraft => 'ما فيها يُقرأ في هذه الصفحة حتى تُعتمد.';

  @override
  String planBecause(String why) {
    return 'لأن: $why';
  }

  @override
  String planCancelledWhy(String why) {
    return 'أُلغيت: $why';
  }

  @override
  String planDecidedOn(String day) {
    return 'اعتُمدت $day';
  }

  @override
  String planChangedFrom(int n) {
    return 'ما الذي تغير عن النسخة $n';
  }

  @override
  String get planTradeOff => 'ما نتركه لأجلها';

  @override
  String get planDifference => 'ما الذي تغير';

  @override
  String planBetween(int a, int b) {
    return 'من النسخة $a إلى النسخة $b';
  }

  @override
  String get planWhyChanged => 'لماذا تغيرت';

  @override
  String get planEased => 'ما صار أسهل';

  @override
  String get planEveryChange => 'كل ما تغير';

  @override
  String get planSame => 'لا فرق بين النسختين فيما تراه.';

  @override
  String planWasValue(String v) {
    return 'كان: $v';
  }

  @override
  String planNowValue(String v) {
    return 'صار: $v';
  }

  @override
  String get dutyOwnerHidden => 'المسؤول: لا يظهر لك';

  @override
  String get dutyOwnerNone => 'بلا مسؤول';

  @override
  String get dutyTabProcedures => 'الإجراءات';

  @override
  String get dutyWebCalendar =>
      'كتابة الإجراءات واعتمادها، والتقويم، في Hub على الويب.';

  @override
  String get dutyWeekUnsure =>
      'لا متأخر فيما يظهر لك، وبعض المواعيد محجوب عنك فقد يكون فيه ما تأخر.';

  @override
  String dutyAskOther(String act) {
    return 'المطلوب ممن يملكه: $act';
  }

  @override
  String get riskUnproven => 'أُغلقت بلا دليل قائم';

  @override
  String get riskUnprovenNote =>
      'لا يثبت شيء أنها زالت. أسند دليلها أو أعد فتحها.';

  @override
  String get riskScoreHidden => 'درجته لا تظهر لك';

  @override
  String get riskClosed => 'خطر مغلق';

  @override
  String shownOf(int n, int total) {
    return 'يظهر $n من $total.';
  }

  @override
  String get procNone => 'لا إجراءات عمل مكتوبة لهذه الشركة.';

  @override
  String procApproved(String day) {
    return 'اعتُمدت $day';
  }

  @override
  String get procWaiting => 'نسخة تنتظر الاعتماد';

  @override
  String get procDraft => 'مسودة لم تُرسل';

  @override
  String get procAck => 'يُقر الموظفون بقراءته';

  @override
  String get procUnapproved => 'بلا نسخة معتمدة';

  @override
  String get procClaimed => 'مكتوب «سارية» ولم تُعتمد له نسخة.';

  @override
  String get proofLink => 'اربط سجلاً دليلاً';

  @override
  String get proofLinkFrom => 'من أي سجلات';

  @override
  String get proofLinkMissing => 'اختر السجل أولاً';

  @override
  String get proofLinkDates =>
      'السجل يُحكم عليه بتاريخه المسجل. اكتب التاريخ هنا إن لم يكن له تاريخ.';

  @override
  String get proofSeen => 'تاريخه';

  @override
  String get proofLinkSend => 'اربط السجل';

  @override
  String get proofLinked => 'رُبط السجل دليلاً';

  @override
  String get proofOpenFile => 'افتح الملف';

  @override
  String get proofWithdraw => 'اسحب الدليل';

  @override
  String get proofWithdrawFile =>
      'يبقى الملف في مرفقات السجل، ولا يُحتسب دليلاً بعدها.';

  @override
  String get proofWithdrawBody =>
      'يبقى السجل المربوط كما هو، ولا يُحتسب دليلاً بعدها.';

  @override
  String get proofWithdrawn => 'سُحب الدليل';

  @override
  String get contDepHidden => 'زمن تعافيها لا يظهر لك';

  @override
  String get payBankMasked =>
      'حساب المستند محجوب عنك. إن كان له حساب سُجلت الدفعة عليه ما لم تختر غيره.';

  @override
  String get payBankMaybe => 'حساب المستند إن كان له';

  @override
  String get notifOnWeb => 'هذه الشاشة في Hub على الويب.';

  @override
  String get notifChannels => 'أين يصلك كل نوع';

  @override
  String get notifChannelsHint => 'الجرس في Hub يصله كل شيء. وهذه قنوات فوقه.';

  @override
  String notifLocked(String names) {
    return '$names: لا يُطفأ لهذا النوع.';
  }

  @override
  String notifQuiet(String from, String to) {
    return 'ساعات الهدوء من $from إلى $to بتوقيت المنشأة: يتأجل الدفع إلى نهايتها، والحرج يصل في وقته.';
  }

  @override
  String get readsTitle => 'من قرأ السجل';

  @override
  String readsSince(String day) {
    return 'بدأ التسجيل $day.';
  }

  @override
  String readsStopped(String day) {
    return 'وتوقف $day.';
  }

  @override
  String get readsOff => 'والتسجيل متوقف الآن.';

  @override
  String readsKeep(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يُحفظ $n يوم.',
      many: 'يُحفظ $n يوماً.',
      few: 'يُحفظ $n أيام.',
      two: 'يُحفظ يومين.',
      one: 'يُحفظ يوماً واحداً.',
    );
    return '$_temp0';
  }

  @override
  String get readsNone => 'لم تُسجل له قراءة قبل قراءتك هذه.';

  @override
  String get readsGone => 'حساب محذوف';

  @override
  String readsSaw(String names) {
    return 'عُرض له: $names';
  }

  @override
  String get readsMore => 'هذه أحدث القراءات، وقبلها غيرها في Hub على الويب.';

  @override
  String get recordKept => 'بقي على حاله';

  @override
  String get recordKeptHint => 'استُعيدت النسخة، إلا هذه الحقول.';

  @override
  String get recordKeptAll => 'لم يتغير شيء: هذه الحقول لا تُستعاد من النسخة.';

  @override
  String get approvalMineFailed => 'تعذر تحميل «طلباتي».';

  @override
  String get listJoin => '، ';

  @override
  String get approvalTakeBackMin => 'ثلاثة أحرف على الأقل';

  @override
  String get errIncomplete => 'وصل رد الخادم ناقصاً، فلا يُعرض منه شيء.';

  @override
  String get srcTitle => 'المصادر ومطابقتها';

  @override
  String get srcAbout => 'هل اكتمل ما استوردناه، وهل يطابق أودو';

  @override
  String get srcNone => 'لا مصدر مربوطاً يُعرض حاله.';

  @override
  String srcSince(String day) {
    return 'البيانات من $day';
  }

  @override
  String get srcNow => 'الآن';

  @override
  String get srcMonths => 'شهراً شهراً';

  @override
  String get srcNotCompared => 'لم يُقارن بأودو بعد.';

  @override
  String srcDiffers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مقارنة لا تطابق',
      few: '$n مقارنات لا تطابق',
      two: 'مقارنتان لا تطابقان',
      one: 'مقارنة واحدة لا تطابق',
    );
    return '$_temp0';
  }

  @override
  String srcMoved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تغيّرت أثناء المقارنة',
      two: 'اثنتان تغيّرتا أثناء المقارنة',
      one: 'واحدة تغيّرت أثناء المقارنة',
    );
    return '$_temp0';
  }

  @override
  String srcFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تعذّرت',
      two: 'اثنتان تعذّرتا',
      one: 'واحدة تعذّرت',
    );
    return '$_temp0';
  }

  @override
  String srcAgrees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تطابق',
      two: 'اثنتان تطابقان',
      one: 'واحدة تطابق',
    );
    return '$_temp0';
  }

  @override
  String srcAt(String at) {
    return 'قورن $at';
  }

  @override
  String get srcFigure => 'الرقم';

  @override
  String get srcTheirs => 'في أودو';

  @override
  String get srcOurs => 'عندنا';

  @override
  String get srcDiff => 'الفرق';

  @override
  String get rateTitle => 'أسعار الصرف';

  @override
  String get rateAbout => 'آخر سعر مسجل لكل عملة ومن نشره';

  @override
  String rateOn(String day) {
    return 'سعر $day';
  }

  @override
  String get rateNone => 'لا سعر مسجلاً حتى هذا اليوم.';

  @override
  String get rateWhere => 'الأسعار تُكتب من Hub على الويب.';

  @override
  String rateSays(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get rateNoSource => 'لم يُكتب من نشره';

  @override
  String get rateInverted => 'محسوب من السعر المعكوس';

  @override
  String get rateOld =>
      'مضى عليه أكثر من 31 يوماً، فلا تُحوَّل به المبيعات ولا الدفاتر.';

  @override
  String get closeTitle => 'إقفال الفترات';

  @override
  String get closeAbout => 'حتى متى أُقفلت الدفاتر، ومن طلب ومن اعتمد';

  @override
  String get closeOpen => 'لا فترة مقفلة';

  @override
  String closeThrough(String day) {
    return 'الدفاتر مقفلة حتى $day';
  }

  @override
  String get closeMeans =>
      'ما كان تاريخه في فترة مقفلة لا يُكتب ولا يُعدَّل ولا يُحذف.';

  @override
  String get closeAsk => 'اطلب الإقفال';

  @override
  String get closeDay => 'آخر يوم يُقفل';

  @override
  String closeAskThrough(String day) {
    return 'إقفال الدفاتر حتى $day';
  }

  @override
  String get closeNote => 'ملاحظة (اختيارية)';

  @override
  String get closeAsked => 'أُرسل الطلب، ويعتمده غيرك.';

  @override
  String get closeWaiting => 'طلب ينتظر القرار';

  @override
  String get closeEntries => 'القيود في هذه الفترة';

  @override
  String get closeDocuments => 'المستندات في هذه الفترة';

  @override
  String closeBlocked(int entries, int documents) {
    return 'في الفترة مسودات تمنع الإقفال. القيود: $entries، المستندات: $documents.';
  }

  @override
  String get closeApprove => 'اعتمد الإقفال';

  @override
  String closeApproveThrough(String day) {
    return 'تُقفل الدفاتر حتى $day؟';
  }

  @override
  String get closeApproved => 'أُقفلت الفترة.';

  @override
  String get closeRefuse => 'ارفض الطلب';

  @override
  String get closeRefused => 'رُفض الطلب.';

  @override
  String get closeWithdraw => 'اسحب طلبي';

  @override
  String get closeWithdrawn => 'سُحب الطلب.';

  @override
  String get closeReopen => 'أعد فتح الفترة';

  @override
  String closeReopenThrough(String day) {
    return 'إعادة فتح ما أُقفل حتى $day';
  }

  @override
  String get closeReopened => 'أُعيد فتح الفترة.';

  @override
  String get closeHistory => 'ما سبق';

  @override
  String get closeBy => 'الطلب';

  @override
  String get closeDecided => 'القرار';

  @override
  String get closeOpened => 'إعادة الفتح';

  @override
  String get kindTitle => 'تصنيف الحسابات';

  @override
  String get kindAbout => 'نوع كل مصروف وإيراد، وما لم يُصنَّف بعد';

  @override
  String get kindNoList => 'تصنيف الحسابات غير متاح الآن';

  @override
  String get kindAllDone => 'كل الحسابات مصنّفة';

  @override
  String kindWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n حساب ينتظر تصنيفه',
      many: '$n حساباً ينتظر تصنيفه',
      few: '$n حسابات تنتظر تصنيفها',
      two: 'حسابان ينتظران تصنيفهما',
      one: 'حساب واحد ينتظر تصنيفه',
    );
    return '$_temp0';
  }

  @override
  String kindPeriod(String from, String to) {
    return 'المبالغ من $from إلى $to';
  }

  @override
  String get kindReadOnly => 'يصنّفها من يحرّر القيود.';

  @override
  String get kindEmpty => 'لا حساب تحرّك في هذه الفترة.';

  @override
  String get kindNone => 'بلا تصنيف';

  @override
  String get kindStated => 'من نوع الحساب في أودو';

  @override
  String kindMaybe(String kind, String why) {
    return 'قد يكون: $kind. $why';
  }

  @override
  String kindSuggested(String kind) {
    return '$kind (مقترح)';
  }

  @override
  String get kindSave => 'احفظ التصنيف';

  @override
  String get kindSaved => 'حُفظ التصنيف.';

  @override
  String get chgTitle => 'ما تغيّر';

  @override
  String get chgAbout => 'ما تغيّر في الشركة ويستحق نظرة، بأرقامه';

  @override
  String get chgOne => 'تفصيل الملاحظة';

  @override
  String get chgNothing => 'نُظر فيه، ولا شيء يستحق الملاحظة.';

  @override
  String get chgNotJudged => 'لم يُحكم فيه بعد.';

  @override
  String get chgOwnTask => 'مهمة للمراجعة';

  @override
  String get chgProposed =>
      'اقترحها النظام مما لوحظ. لا تُفتح مهمة حتى تعتمدها.';

  @override
  String get chgRejected => 'رُفض الاقتراح.';

  @override
  String get chgPlan => 'الخطة والموازنة';

  @override
  String chgLimit(String amount) {
    return 'الدفعة كبيرة إذا بلغت $amount. الحد يكتبه المالك من الويب.';
  }

  @override
  String chgHidden(String what) {
    return 'محجوب عنك: $what';
  }

  @override
  String chgAgainst(String span) {
    return 'مقابل: $span';
  }

  @override
  String chgSince(String day) {
    return 'نُبّه إليها $day';
  }

  @override
  String chgSeenBy(String who, String day) {
    return 'يتابعها $who منذ $day';
  }

  @override
  String get chgOpen => 'افتح ما خلفها';

  @override
  String get chgGone => 'زالت هذه الملاحظة: لم تعد تنطبق عليها القاعدة.';

  @override
  String get chgRule => 'القاعدة';

  @override
  String get chgBehind => 'البنود خلفها';

  @override
  String chgPrice(String price) {
    return 'سعر الوحدة $price';
  }

  @override
  String get auditTitle => 'تدقيق الدفاتر';

  @override
  String get auditAbout => 'ما لا يتفق في السجل المستورد، والقرار فيه';

  @override
  String get auditPartyHidden => 'الطرف محجوب عنك';

  @override
  String get auditNoNames => 'أسماء الأطراف محجوبة عنك.';

  @override
  String auditOnly(String check) {
    return 'فحص واحد: $check';
  }

  @override
  String get auditNone => 'فُحص كل شيء، ولا ملاحظة تنتظر.';

  @override
  String get auditNoneSome =>
      'لا ملاحظة تنتظر فيما فُحص. وما لم يُفحص مذكور تحت.';

  @override
  String get auditNoneHere => 'لا شيء هنا.';

  @override
  String get auditPending => 'لم ينته الفحص بعد.';

  @override
  String get auditChecks => 'الفحوص';

  @override
  String auditHidden(String what) {
    return 'فحوص محجوبة عنك مع رصيد البنوك: $what';
  }

  @override
  String get auditFound => 'فيه ملاحظات';

  @override
  String get auditClean => 'سليم';

  @override
  String get auditNotChecked => 'لم يُفحص';

  @override
  String get auditWaits => 'ينتظر الفحص';

  @override
  String get auditCheckMore => 'قاعدة الفحص وسنواته';

  @override
  String get auditUnsure => 'قرينة لا حكم: قد يكون صحيحاً.';

  @override
  String auditYearFound(int found, int of) {
    return '$found من $of فيها ملاحظة';
  }

  @override
  String auditYearClean(int of) {
    return '$of فُحصت، ولا ملاحظة';
  }

  @override
  String get auditShow => 'اعرض ما ينتظر منه';

  @override
  String get auditOne => 'الملاحظة';

  @override
  String get auditReference => 'المرجع';

  @override
  String get auditDay => 'التاريخ';

  @override
  String get auditParty => 'الطرف';

  @override
  String auditGone(String day) {
    return 'زالت في $day: لم تعد في السجل.';
  }

  @override
  String get auditDecision => 'القرار';

  @override
  String get auditUndecided => 'لم يُقل فيها شيء بعد';

  @override
  String get auditAccept => 'اقبله كما هو';

  @override
  String get auditAgain => 'أعدها إلى الانتظار';

  @override
  String get auditSaved => 'حُفظ القرار.';

  @override
  String get auditNoLonger =>
      'تغيّر السجل بعد هذا القرار، فعادت الملاحظة إلى الانتظار.';

  @override
  String get auditDo => 'ما يُعمل';

  @override
  String get auditRule => 'كيف وُجدت';

  @override
  String get auditLines => 'سطور الحساب';

  @override
  String auditDocument(String name) {
    return 'المستند $name';
  }

  @override
  String get auditWithheld => 'بعض المستند محجوب عنك.';

  @override
  String get auditItems => 'البنود';

  @override
  String auditQuantity(String n) {
    return 'الكمية $n';
  }

  @override
  String get auditEntry => 'القيد';

  @override
  String get auditAccount => 'الحساب';

  @override
  String get auditDebit => 'مدين';

  @override
  String get auditCredit => 'دائن';

  @override
  String get lawTitle => 'الملف القانوني';

  @override
  String get lawAboutAll =>
      'الكيانات ومن يملكها، ومواعيد القضايا والتراخيص والمراسلات';

  @override
  String lawWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n اقتراح ربط ينتظر من يتحقق منه.',
      few: '$n اقتراحات ربط تنتظر من يتحقق منها.',
      two: 'اقتراحا ربط ينتظران من يتحقق منهما.',
      one: 'اقتراح ربط واحد ينتظر من يتحقق منه.',
    );
    return '$_temp0';
  }

  @override
  String get lawNear => 'ما يقترب';

  @override
  String get lawNearNone => 'لا موعد قريب.';

  @override
  String get lawNearHidden => 'المواعيد محجوبة عنك.';

  @override
  String lawNearWithout(String what) {
    return 'لا تدخل هنا مواعيد ما لا تقرؤه: $what';
  }

  @override
  String get lawDatesOnly =>
      'تظهر لك المواعيد وحدها. ملفات الكيانات محجوبة عنك.';

  @override
  String lawOn(String day) {
    return 'الموعد $day';
  }

  @override
  String lawWas(String day) {
    return 'كان الموعد $day';
  }

  @override
  String get lawEntities => 'الكيانات';

  @override
  String get lawEntitiesNone => 'لا كيان مكتوباً بعد.';

  @override
  String lawCompanyState(String company, String state) {
    return '$company: $state';
  }

  @override
  String get lawCompanyHidden => 'شركة محجوبة عنك';

  @override
  String get lawStart => 'ابدأ ملف كيان';

  @override
  String get lawWithout => 'شركات لا كيان لها بعد';

  @override
  String get lawEntity => 'الكيان';

  @override
  String get lawAsNow => 'كما هو اليوم';

  @override
  String lawAsWas(String day) {
    return 'كما كان في $day';
  }

  @override
  String get lawPastNote =>
      'قراءة ليوم مضى. المواعيد والقضايا والربط حال اليوم، فلا تظهر.';

  @override
  String get lawToNow => 'ارجع إلى اليوم';

  @override
  String get lawLater => 'يبدأ لاحقاً';

  @override
  String lawFrom(String day) {
    return 'من $day';
  }

  @override
  String lawUntil(String day) {
    return 'حتى $day';
  }

  @override
  String lawSource(String title) {
    return 'المصدر: $title';
  }

  @override
  String get lawSourceHidden => 'لها مصدر محجوب عنك';

  @override
  String get lawUnsourced => 'بلا مصدر مكتوب';

  @override
  String get lawOpenSource => 'افتح المصدر';

  @override
  String get lawIdentity => 'الهوية';

  @override
  String get lawDifferences => 'اختلاف مع صفحة الشركة';

  @override
  String get lawDifferencesNote => 'صحّح أيهما كُتب خطأً.';

  @override
  String get lawHere => 'في الملف';

  @override
  String get lawThere => 'في صفحة الشركة';

  @override
  String get lawNotWritten => 'غير مكتوب';

  @override
  String get lawAdd => 'أضف إلى الملف';

  @override
  String get lawFact => 'حقيقة في الملف';

  @override
  String get lawGaps => 'ما ينقص الملف';

  @override
  String get lawWriteIt => 'اكتبه';

  @override
  String get lawHasNone => 'ليس له';

  @override
  String get lawNotes => 'ملاحظات';

  @override
  String get lawAccess => 'من يفتح الملف';

  @override
  String get lawLog => 'سجل الملف';

  @override
  String get lawLogNone => 'لم يُكتب شيء بعد.';

  @override
  String get lawDiscard => 'احذف المسودة';

  @override
  String lawDiscardBody(String name) {
    return 'تُحذف مسودة «$name» ولا تعود.';
  }

  @override
  String lawProposal(String company) {
    return 'ربط ينتظر التحقق: $company';
  }

  @override
  String lawProposedBy(String who) {
    return 'اقترحه $who';
  }

  @override
  String get lawUnknownEntity => 'لا يُعرف من كتب هوية الكيان كما هي الآن.';

  @override
  String get lawUnknownCompany => 'لا يُعرف من كتب هوية الشركة كما هي الآن.';

  @override
  String get lawVerifyLink => 'تحققت، هما واحد';

  @override
  String get lawRefuseLink => 'ليسا واحداً';

  @override
  String get lawOwners => 'الملكية';

  @override
  String get lawPrivate => 'الملكية وما هو خاص محجوب عنك.';

  @override
  String get lawShares => 'الحصص';

  @override
  String lawSharesLeft(String left) {
    return 'لم يُكتب مالك $left';
  }

  @override
  String get lawOpenFile => 'افتح ملفه';

  @override
  String lawClosed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'و$n مغلقة',
      two: 'واثنتان مغلقتان',
      one: 'وواحدة مغلقة',
    );
    return '$_temp0';
  }

  @override
  String get lawNone => 'لا شيء.';

  @override
  String get lawCompanies => 'الشركات المرتبطة';

  @override
  String get lawCompaniesNone => 'لم تُربط به شركة بعد.';

  @override
  String lawCompaniesHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'و$n شركة محجوبة عنك',
      few: 'و$n شركات محجوبة عنك',
      two: 'وشركتان محجوبتان عنك',
      one: 'وشركة محجوبة عنك',
    );
    return '$_temp0';
  }

  @override
  String get lawLink => 'اقترح ربط شركة';

  @override
  String get lawLinkBasis => 'على ماذا بُني (اختياري)';

  @override
  String get lawLinkAsk => 'اقترح';

  @override
  String get lawUnlink => 'أنهِ الربط';

  @override
  String get lawRegistrations => 'التراخيص والتسجيلات';

  @override
  String get lawCases => 'القضايا';

  @override
  String get lawLetters => 'المراسلات';

  @override
  String get lawActs => 'المحاضر';

  @override
  String get lawCompany => 'ملف الشركة';

  @override
  String get lawCompanyWaiting => 'اقتُرح ربطها بكيان، ولم يُتحقق منه بعد.';

  @override
  String get lawCompanyNone => 'لا كيان قانونياً مكتوباً لها.';

  @override
  String get lawFactsNone => 'لم يُكتب شيء في ملفها بعد.';

  @override
  String lawUnknown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شيئاً لا نعرفه عنه',
      few: '$n أشياء لا نعرفها عنه',
      two: 'شيئان لا نعرفهما عنه',
      one: 'شيء واحد لا نعرفه عنه',
    );
    return '$_temp0';
  }

  @override
  String get lawLate => 'فيه موعد فات';

  @override
  String lawVerifiedBy(String who) {
    return 'تحقق منها $who';
  }

  @override
  String lawClosedBy(String who) {
    return 'أنهاها $who';
  }

  @override
  String get lawGive => 'امنح الوصول';

  @override
  String get lawGiveNobody => 'لا أحد يُمنح الوصول الآن.';

  @override
  String get lawGiveTo => 'لمن';

  @override
  String get lawGiveWhy => 'لماذا يحتاجه';

  @override
  String get lawGiveWhyMin => 'عشرة أحرف على الأقل';

  @override
  String get lawGiveUntil => 'ينتهي في';

  @override
  String get lawGiveUntilHint => 'بلا يوم يبقى حتى يُسحب.';

  @override
  String get lawGiveReads => 'يقرأ الملف. واختر ما فوق القراءة:';

  @override
  String get lawGrants => 'من مُنح الوصول';

  @override
  String get lawGrantsNone => 'لم يُمنح لأحد.';

  @override
  String get lawThrough => 'من يفتحه بدوره';

  @override
  String get lawThroughNote =>
      'لا يُسحب من هنا: يفتحونه لأن أدوارهم تقرأ ملفات هذه الشركات.';

  @override
  String get lawTake => 'اسحب الوصول';

  @override
  String lawTakeFrom(String who) {
    return 'سحب الوصول من $who';
  }

  @override
  String get lawGrantOn => 'قائم';

  @override
  String get lawGrantLater => 'يبدأ لاحقاً';

  @override
  String get lawGrantEnded => 'انتهى';

  @override
  String get lawGrantTaken => 'سُحب';

  @override
  String get lawReads => 'يقرأ';

  @override
  String lawGivenBy(String who) {
    return 'منحه $who';
  }

  @override
  String lawTakenBy(String who) {
    return 'سحبه $who';
  }

  @override
  String lawForCompany(String company) {
    return 'يُقترح ربطه بـ$company، ويتحقق منه غيرك.';
  }

  @override
  String get lawHow => 'ما الذي حدث';

  @override
  String get lawHowChanged => 'تغيّر';

  @override
  String get lawHowWrong => 'كان خطأً';

  @override
  String get lawHowFrom => 'تغيّر من يوم';

  @override
  String get lawHowWhy => 'ما الخطأ الذي تصححه';

  @override
  String get lawChoose => 'اختر';

  @override
  String lawRequired(String field) {
    return '$field (لازم)';
  }

  @override
  String get lawFromDay => 'من يوم';

  @override
  String get lawFromHint =>
      'إن لم تعرف متى بدأت فاكتب أول يوم تعرف أنها صحيحة فيه.';

  @override
  String get lawFromChange => 'تنتهي الحالية في الليلة التي قبله.';

  @override
  String get lawToDay => 'حتى يوم';

  @override
  String get lawToHint => 'بلا يوم: ما زالت قائمة.';

  @override
  String get lawLastDay => 'آخر يوم لها';

  @override
  String get lawSourceField => 'المصدر';

  @override
  String get lawSourceNote => 'موضعها في المصدر، أو من أين عُرفت';

  @override
  String get lawWantsPaper => 'هذه تُكتب بورقتها.';

  @override
  String lawWroteBy(String who) {
    return 'كتبه $who';
  }

  @override
  String get lawTwinTitle => 'مثله مكتوب';

  @override
  String get lawTwinGo => 'اكتبه على أي حال';

  @override
  String get lawPaid => 'مدفوع';

  @override
  String get lawOwed => 'لم يُدفع';

  @override
  String lawPart(String left) {
    return 'دُفع بعضه، وبقي $left';
  }

  @override
  String get lawWord => 'مكتوب بلا مستند';

  @override
  String get lawUnseen => 'مستنده محجوب عنك';

  @override
  String get lawVoid => 'لا يُحسب';

  @override
  String get lawStateUnknown => 'حاله غير معروفة';

  @override
  String lawPaperNo(String no) {
    return 'المستند $no';
  }

  @override
  String get lawOpenPaper => 'افتح المستند';

  @override
  String get lawAbout => 'عن القضية';

  @override
  String get lawContested => 'ما اعتُرض به عليها';

  @override
  String get lawAboutUnknown =>
      'لم يُكتب على أي قضية هذا الاعتراض أو الاستئناف.';

  @override
  String get lawCosts => 'الكلفة';

  @override
  String get lawCostsHidden => 'مبالغ القضية محجوبة عنك.';

  @override
  String get lawCostsNone => 'لا كلفة مكتوبة بعد.';

  @override
  String lawPaidIn(String currency) {
    return 'المدفوع بـ$currency';
  }

  @override
  String lawOwedNote(String amount) {
    return 'لم يُدفع: $amount';
  }

  @override
  String lawCostsUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سطور مستنداتها محجوبة عنك، ولم تدخل المجموع.',
      two: 'سطران مستنداهما محجوبان عنك، ولم يدخلا المجموع.',
      one: 'سطر واحد مستنده محجوب عنك، ولم يدخل المجموع.',
    );
    return '$_temp0';
  }

  @override
  String lawCostsVoid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سطور لا تُحسب.',
      two: 'سطران لا يُحسبان.',
      one: 'سطر واحد لا يُحسب.',
    );
    return '$_temp0';
  }

  @override
  String get lawCostAdd => 'أضف كلفة';

  @override
  String get lawCostRemove => 'أخرجها من الكلفة';

  @override
  String get lawCostPaper => 'وصل مستندها';

  @override
  String get lawCostKind => 'نوع الكلفة';

  @override
  String get lawCostDenied => 'يكتب كلفة القضية من يعدّلها.';

  @override
  String get lawNoPapers => 'لا مستند مالياً يُختار الآن.';

  @override
  String get lawByPaper => 'من مستند';

  @override
  String get lawByWord => 'بلا مستند';

  @override
  String get lawPaper => 'المستند المالي';

  @override
  String get lawAmount => 'المبلغ';

  @override
  String lawAmountIn(String currency) {
    return 'المبلغ بـ$currency';
  }

  @override
  String get lawCurrency => 'العملة';

  @override
  String get lawPaidOn => 'يوم الدفع';

  @override
  String get lawActHead => 'اعتماد المحضر';

  @override
  String get lawActHidden => 'حال المحضر محجوبة عنك.';

  @override
  String get lawActDraft => 'مسودة لم تُعتمد';

  @override
  String get lawActApproved => 'معتمد';

  @override
  String get lawActCancelled => 'ملغى';

  @override
  String get lawActRefused => 'رُدّ الطلب الأخير';

  @override
  String get lawActBlind =>
      'حُجب عنك بعض المحضر، فلا تعتمده ولا يُقال ما ينقصه.';

  @override
  String get lawActLacks => 'ينقصه';

  @override
  String get lawActPaper => 'ورقة المحضر';

  @override
  String lawApprovedBy(String who) {
    return 'اعتمده $who';
  }

  @override
  String lawCancelledBy(String who) {
    return 'ألغاه $who';
  }

  @override
  String lawRefusedBy(String who) {
    return 'ردّ الطلب $who';
  }

  @override
  String get lawWaitsApprove => 'طُلب اعتماده';

  @override
  String get lawWaitsCancel => 'طُلب إلغاؤه';

  @override
  String lawAskedBy(String who) {
    return 'طلبه $who';
  }

  @override
  String get lawWaitsStale =>
      'تغيّر المحضر بعد الطلب، فلا يُحسم. يُطلب من جديد.';

  @override
  String get lawApprove => 'اعتمد المحضر';

  @override
  String get lawApproveCancel => 'اعتمد الإلغاء';

  @override
  String get lawAsk => 'اطلب الاعتماد';

  @override
  String get lawAskCancel => 'اطلب الإلغاء';

  @override
  String get lawRests => 'لا يُلغى ما دام عليه';

  @override
  String lawActWrites(String what) {
    return 'اكتب في ملف الكيان: $what';
  }

  @override
  String get lawDividend => 'توزيع الأرباح';

  @override
  String get lawDividendHidden => 'أرباح المحضر محجوبة عنك.';

  @override
  String get lawDivTotal => 'ما وُزّع';

  @override
  String get lawDivLeft => 'الباقي';

  @override
  String get lawDivOver => 'زاد عن النصيب';

  @override
  String get lawDivDue => 'النصيب';

  @override
  String get lawDivLoose => 'دُفع ولا يُعرف لمن';

  @override
  String get lawDivLooseNote => 'لا تُكتب دفعة بعده حتى يُقال لمن هو.';

  @override
  String lawDivUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دفعات مستنداتها محجوبة عنك، فلا يُعرف كم بقي.',
      two: 'دفعتان مستنداهما محجوبان عنك، فلا يُعرف كم بقي.',
      one: 'دفعة واحدة مستندها محجوب عنك، فلا يُعرف كم بقي.',
    );
    return '$_temp0';
  }

  @override
  String get lawPayments => 'الدفعات';

  @override
  String get lawPay => 'اكتب دفعة';

  @override
  String get lawPayDenied => 'لا تُكتب دفعة على هذا المحضر الآن.';

  @override
  String get lawPayTo => 'المالك';

  @override
  String get lawPayRef => 'رقم التحويل أو الشيك (لازم)';

  @override
  String lawPayRefIs(String ref) {
    return 'رقم التحويل $ref';
  }

  @override
  String get lawPayUnknown => 'صاحبها غير معروف';

  @override
  String get lawPayLoose => 'لا يُعرف لمن هي من ملّاك يوم القرار.';

  @override
  String get lawPayNotOwner => 'ليست لأحد من ملّاك يوم القرار.';

  @override
  String get lawPayByName =>
      'تتبعه باسمه فقط: تغيّرت حصته بعدها ولا رقم هوية يثبتها.';

  @override
  String lawSaidBy(String who) {
    return 'قال لمن هي $who';
  }

  @override
  String get lawSaidSome => 'قيل لمن هي';

  @override
  String lawLeft(String amount) {
    return 'بقي $amount';
  }

  @override
  String get lawUnpay => 'أزل الدفعة';

  @override
  String get lawWhose => 'لمن هذه الدفعة';

  @override
  String get lawWhoseNone => 'ليست لأحد منهم';

  @override
  String get lawWhoseWhy => 'كيف عُرف لمن هي';

  @override
  String get lawReply => 'الرد';

  @override
  String get lawLetterHidden => 'حال المراسلة محجوبة عنك.';

  @override
  String lawReplyLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تأخر $n يوماً',
      few: 'تأخر $n أيام',
      two: 'تأخر يومين',
      one: 'تأخر يوماً',
    );
    return '$_temp0';
  }

  @override
  String get lawMoreReplies => 'ردود أخرى';

  @override
  String get lawDrafts => 'ردود لم تُرسل';

  @override
  String get lawLetterAbout => 'ردّ على';

  @override
  String get lawReplyWaits => 'تنتظر رداً يُسجَّل أنه أُرسل.';

  @override
  String get lawReplyWrite => 'اكتب الرد';

  @override
  String get lawPrivilege => 'السرية المهنية';

  @override
  String get lawPrivileged => 'سرية مهنياً';

  @override
  String get lawPrivilegeOff => 'ليست سرية مهنياً';

  @override
  String get lawPrivilegedMeans => 'لا يعرف بها إلا حامل إذنها.';

  @override
  String get lawWithDocument =>
      'سريتها من الوثيقة التي هي ملفها، فتُرفع عن الوثيقة.';

  @override
  String get lawMark => 'ضع السرية المهنية';

  @override
  String get lawMarkWhy => 'عمَّ هذه الورقة، ومع أي محامٍ';

  @override
  String get lawMarkNote => 'بعدها لا يراها إلا حامل إذنها.';

  @override
  String get lawMarkCase => 'عن أي قضية';

  @override
  String get lawMarkNoCase => 'ليست عن قضية';

  @override
  String get lawLift => 'ارفع السرية';

  @override
  String get lawLiftNote => 'بعدها يراها كل من يرى سجلها.';

  @override
  String get lawSame => 'الملف نفسه في مكان آخر';

  @override
  String get lawSameNote => 'وهناك بلا سرية: يفتحه من يصله.';

  @override
  String lawSameUnseen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'و$n أماكن محجوبة عنك',
      two: 'ومكانان محجوبان عنك',
      one: 'ومكان آخر محجوب عنك',
    );
    return '$_temp0';
  }

  @override
  String lawPanelFailed(String why) {
    return 'تعذر تحديث الملف القانوني. $why';
  }

  @override
  String get pickSearch => 'ابحث';

  @override
  String get pickNone => 'لا نتيجة.';

  @override
  String get errStepUpDeclined => 'لم تؤكَّد هويتك، فلم يُنفَّذ شيء.';

  @override
  String get lawDiffers => 'مختلف';

  @override
  String get lawGiveFromHint => 'بلا يوم: يبدأ اليوم.';

  @override
  String lawSomeOf(int n, int total) {
    return 'يظهر $n من $total';
  }

  @override
  String get closeNothingLeft => 'أُقفل حتى أمس، فلا يوم يُقفل الآن.';

  @override
  String domainAccessUnknown(String why) {
    return 'قد تغيب مداخل عن هذه القائمة: لم يُعرف ما تفتحه منها. $why';
  }

  @override
  String booksChartsFailed(String why) {
    return 'تعذّر رسم هذه القائمة: $why';
  }

  @override
  String get formSavingTitle => 'الحفظ جارٍ';

  @override
  String get formSavingBody =>
      'إن خرجت الآن فقد يُحفظ ما أرسلته ولا تعرف نتيجته.';

  @override
  String get formLeave => 'خروج';

  @override
  String get formWait => 'انتظار النتيجة';

  @override
  String get errMaybeSaved =>
      'تعذر الاتصال، وقد يكون ما أرسلته حُفظ. تحقق منه أولاً، ولا تعد إرساله إلا إن لم تجده.';

  @override
  String get recordVersionMaybeMine =>
      'انقطع الاتصال أثناء حفظ سابق، فقد يكون تعديلك حُفظ، أو عدّل السجل غيرك. حمّل نسخة الخادم وتحقق منها قبل أن تحفظ ثانية.';

  @override
  String get logoutAllFailed =>
      'لم يؤكد الخادم خروج أجهزتك، وما زلت داخلاً هنا. أعد المحاولة، أو اخرج من هذا الجهاز وحده.';

  @override
  String get logoutAllTrackingStopped => 'وتوقف تتبع موقعك.';

  @override
  String get logoutTrackingUnsent =>
      'خرجت، ولم يؤكد الخادم وصول آخر نقاط تتبعك، ولن تُرسل.';

  @override
  String kpiTrendSay(String first, String last) {
    return 'الاتجاه: من $first إلى $last';
  }

  @override
  String shortAbout(String amount) {
    return 'نحو $amount';
  }

  @override
  String shortThousand(String n) {
    return '$n ألف';
  }

  @override
  String shortMillion(String n) {
    return '$n مليون';
  }

  @override
  String shortBillion(String n) {
    return '$n مليار';
  }

  @override
  String get salesDays => 'كل يوم في آخر ثلاثة عشر أسبوعاً';

  @override
  String get salesDayNone => 'صفر';

  @override
  String salesDayMost(String amount) {
    return 'أكبر يوم $amount';
  }

  @override
  String salesDayLeast(String amount) {
    return 'أدنى يوم $amount';
  }

  @override
  String get salesDayDocs => 'مستندات هذا اليوم';

  @override
  String get salesDaysTable => 'الأيام في جدول';

  @override
  String get salesDay => 'اليوم';

  @override
  String salesDayAmount(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get cosTitle => 'مقارنة الشركات';

  @override
  String get cosAbout => 'مبيعات كل شركة وأسابيعها بمقياس واحد';

  @override
  String get cosEmpty => 'لا شركة لها أرقام مبيعات.';

  @override
  String cosPeriod(String period, String before) {
    return '$period، مقابل $before.';
  }

  @override
  String cosMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شركة أخرى لا تظهر هنا',
      few: '$count شركات أخرى لا تظهر هنا',
      two: 'شركتان أخريان لا تظهران هنا',
      one: 'شركة أخرى لا تظهر هنا',
    );
    return '$_temp0';
  }

  @override
  String get cosSilent => 'شركات بلا أرقام';

  @override
  String cosWas(String amount) {
    return 'كان $amount';
  }

  @override
  String get cosNoBefore => 'ما قبله غير معلوم';

  @override
  String get cosWhy => 'ما الذي غيّره';

  @override
  String cosWeeks(int count, String currency) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسبوعاً',
      few: '$count أسابيع',
      two: 'أسبوعان',
      one: 'أسبوع واحد',
    );
    return '$_temp0، $currency';
  }

  @override
  String cosScale(String low, String high) {
    return 'المقياس واحد للشركات كلها: من $low إلى $high. المس أسبوعاً لترى أرقامه.';
  }

  @override
  String get cosWeek => 'الأسبوع';

  @override
  String get cosWeeksTable => 'الأسابيع في جدول';

  @override
  String get decTitle => 'ملفات القرار';

  @override
  String get decAbout => 'الخيارات ودليلها، وما كان متوقعاً وما حدث';

  @override
  String get decOne => 'ملف القرار';

  @override
  String get decEmpty => 'لا ملف قرار تملك قراءته.';

  @override
  String decDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قراراً حان يوم مراجعتها',
      few: '$count قرارات حان يوم مراجعتها',
      two: 'قراران حان يوم مراجعتهما',
      one: 'قرار حان يوم مراجعته',
    );
    return '$_temp0';
  }

  @override
  String decReviewOn(String day) {
    return 'المراجعة $day';
  }

  @override
  String get decNoReview => 'لا يوم مراجعة';

  @override
  String get decDue => 'حانت مراجعته';

  @override
  String get decHidden =>
      'ما كُتب في هذا القرار محجوب عنك: الأسباب والمقياس والأقوال.';

  @override
  String get decHiddenWord => 'محجوب عنك';

  @override
  String get decOptions => 'الخيارات';

  @override
  String get decMiddle =>
      'العلامة في منتصف كل شريط هي ترك الأمور كما هي. والرصيد يحسبه Hub من المعايير المكتوبة.';

  @override
  String get decExpected => 'المتوقع والنتيجة';

  @override
  String get decEvidence => 'الدليل';

  @override
  String get decWithheld => 'هناك دليل لا يمكنك الاطلاع عليه.';

  @override
  String get decNoProof => 'لم يُسند إلى هذا القرار دليل.';

  @override
  String get decTasks => 'التنفيذ';

  @override
  String get decTasksHidden => 'لا تملك عرض المهام.';

  @override
  String get decNoTasks => 'لا مهمة مرتبطة بهذا القرار.';

  @override
  String get decBefore => 'الجولات السابقة';

  @override
  String get decOnWeb => 'اعتماد القرار وتسجيل نتيجته في Hub على الويب.';

  @override
  String get decSureHigh => 'الثقة عالية';

  @override
  String get decSureMedium => 'الثقة متوسطة';

  @override
  String get decSureLow => 'الثقة منخفضة';

  @override
  String decRound(int n) {
    return 'الجولة $n';
  }

  @override
  String get decLacks => 'قبل الاعتماد';

  @override
  String decWhy(String name) {
    return 'لماذا اختير «$name»';
  }

  @override
  String get decNoWhy => 'لم يُكتب السبب.';

  @override
  String get decChosen => 'المختار';

  @override
  String get decAhead => 'المتقدم';

  @override
  String decScore(String score) {
    return 'الرصيد $score من 100';
  }

  @override
  String decBetween(String low, String high) {
    return 'بين $low و$high متى عُرف الباقي';
  }

  @override
  String decKnown(String pct) {
    return 'بلا رصيد بعد: المعروف عنه $pct٪';
  }

  @override
  String decBlocked(String why) {
    return 'ممنوع: $why';
  }

  @override
  String get decGain => 'ما يدرّه';

  @override
  String get decWorst => 'في الحالة السيئة';

  @override
  String get decCashNeed => 'النقد اللازم';

  @override
  String get decRisk => 'الخطر';

  @override
  String get decMarks => 'المعايير';

  @override
  String decMark(String name, String weight) {
    return '$name، وزنه $weight٪';
  }

  @override
  String get decBlocks => 'يمنع الخيار';

  @override
  String get decNoMeasure => 'لم يُكتب بمَ تُقاس النتيجة.';

  @override
  String get decHigher => 'الأعلى أفضل';

  @override
  String get decLower => 'الأقل أفضل';

  @override
  String decTolerance(String pct) {
    return 'الهامش $pct٪';
  }

  @override
  String get decWasBefore => 'قبل القرار';

  @override
  String get decWeExpected => 'المتوقع';

  @override
  String get decHappened => 'ما حدث';

  @override
  String get decNotRecorded => 'لم يُسجَّل';

  @override
  String decOff(String pct) {
    return 'الفارق عن المتوقع $pct';
  }

  @override
  String get decNotCause =>
      'تحرّك الرقم بعد القرار لا يثبت أن القرار هو الذي حرّكه.';

  @override
  String decSeen(String day) {
    return 'شوهد $day';
  }

  @override
  String get decOpenRecord => 'افتح السجل';

  @override
  String decAgreedOn(String day) {
    return 'اعتُمدت $day';
  }

  @override
  String decProofOf(String name) {
    return 'عن «$name»';
  }

  @override
  String get figuresTaskKept => 'المهمة محفوظة';

  @override
  String get wfDay => 'اليوم ونهايته';

  @override
  String get wfDayAbout => 'ما بيدهم وما ينتظر وما انتهى، والبحث في أعمالهم';

  @override
  String get wfDayNow => 'اليوم';

  @override
  String wfDayOf(String day) {
    return 'يوم $day';
  }

  @override
  String get wfDayBack => 'عد إلى اليوم';

  @override
  String get wfDayPast => 'ما كان مفتوحاً في يوم مضى لا يُحفظ، فلا يُعرض هنا.';

  @override
  String wfDayNone(String lists) {
    return 'لا شيء في: $lists';
  }

  @override
  String wfDayHidden(String list, String why) {
    return '$list: $why';
  }

  @override
  String get wfFind => 'ابحث فيهم وفي أعمالهم';

  @override
  String wfFound(String q) {
    return 'نتائج «$q»';
  }

  @override
  String get wfFoundNone => 'لا موظف رقمي ولا عمل تراه بهذا الاسم.';

  @override
  String get wfFoundOlder => 'بُحث في أحدث الأعمال وحدها.';

  @override
  String get wfLearning => 'المهارات والمعرفة';

  @override
  String get wfLearningAbout => 'ما يقرؤون به، وما اعتُمد لهم';

  @override
  String get wfLearningWeb =>
      'قراءة فقط. تُوقف المهارة وتُعتمد المعرفة في Hub على الويب.';

  @override
  String get wfLearningNone => 'لا شركة تراها هنا';

  @override
  String get wfSkills => 'المهارات';

  @override
  String wfSkillReads(String what) {
    return 'تقرأ: $what';
  }

  @override
  String get wfSkillStopped => 'موقوفة';

  @override
  String wfSkillStoppedBy(String by, String day) {
    return 'أوقفها $by في $day';
  }

  @override
  String wfSkillBy(String who) {
    return 'يعمل بها: $who';
  }

  @override
  String get wfSkillByNone => 'لا يعمل بها أحد ممن تراهم.';

  @override
  String wfSkillUsed(String n) {
    return 'مرات القراءة بها مؤخراً: $n';
  }

  @override
  String wfSkillEmpty(String n) {
    return 'منها بلا نتيجة: $n';
  }

  @override
  String wfSkillLast(String day) {
    return 'آخرها $day';
  }

  @override
  String wfSkillsIdle(int n) {
    return 'مهارات لا يعمل بها أحد ($n)';
  }

  @override
  String get wfKnowledge => 'المعرفة المعتمدة';

  @override
  String get wfKnowledgeNone => 'لا معرفة معتمدة تراها في هذه الشركة.';

  @override
  String get wfKnowledgeOn => 'يقرؤونها';

  @override
  String get wfKnowledgeOff => 'لا يقرؤونها';

  @override
  String wfKnowledgeUntil(String day) {
    return 'معتمدة حتى $day';
  }

  @override
  String wfKnowledgeBy(String by) {
    return 'اعتمدها $by';
  }

  @override
  String wfKnowledgeOffice(String office) {
    return 'لمكتب $office وحده';
  }

  @override
  String get wfPlans => 'خطط العمل';

  @override
  String get wfPlan => 'خطة عمل';

  @override
  String get wfPlanAsk => 'اطلب عملاً يُقسم عليهم';

  @override
  String get wfPlanAskDo => 'اعرض خطته';

  @override
  String get wfPlanAskNote => 'لا يبدأ شيء قبل أن ترى الخطوات وتسندها.';

  @override
  String get wfPlanWhat => 'المطلوب';

  @override
  String wfPlanBy(String by) {
    return 'طلبها $by';
  }

  @override
  String get wfPlanHidden => 'نص الطلب محجوب عنك';

  @override
  String wfPlanNever(String what) {
    return 'لن يفعل موظف رقمي: $what. ينجزه إنسان بعد القراءة.';
  }

  @override
  String get wfPlanBook => 'كتيّب العمل';

  @override
  String get wfPlanBookNone =>
      'لم يُعرف العمل من كلمات الطلب. اختر الأقرب إليه.';

  @override
  String get wfPlanBookAmong => 'يشبه الطلب أكثر من عمل. اختر واحداً.';

  @override
  String get wfPlanBookAll => 'كل الكتيّبات';

  @override
  String get wfPlanBookOther => 'اختر كتيّباً آخر';

  @override
  String get wfPlanBookSet => 'اختير الكتيّب';

  @override
  String get wfPlanModel => 'اسأل نموذجاً (بكلفة)';

  @override
  String get wfPlanModelAsk => 'سؤال نموذج عن الكتيّب؟';

  @override
  String get wfPlanModelBody =>
      'يُسأل مرة واحدة عن هذا الطلب، وله كلفة. ويبقى لك أن تختار غيره.';

  @override
  String get wfPlanModelDo => 'اسأله';

  @override
  String get wfPlanModelDone => 'أجاب النموذج';

  @override
  String get wfPlanSteps => 'الخطوات';

  @override
  String wfPlanAccepted(int n, int all) {
    return 'قُبل $n من $all';
  }

  @override
  String get wfPlanNobody => 'بلا أحد';

  @override
  String get wfPlanWhoHidden => 'من بيده محجوب عنك';

  @override
  String get wfPlanSkips => 'تمضي الخطة بلاها';

  @override
  String get wfPlanCostHidden => 'الكلفة محجوبة عنك';

  @override
  String get wfPlanWorkHidden => 'مهمتها لا تظهر لك';

  @override
  String wfPlanWhyNot(String why) {
    return 'لا تُسند كما هي: $why';
  }

  @override
  String get wfPlanGive => 'أسند الخطوات';

  @override
  String get wfPlanGiveAsk => 'إسناد الخطوات؟';

  @override
  String get wfPlanGiveBody =>
      'تصير كل خطوة مهمة باسمك عند من يأخذها، وتبدأ كلفتها ضمن سقفه.';

  @override
  String get wfPlanGiven => 'أُسندت الخطوات';

  @override
  String get wfPlanDrop => 'اترك هذه الخطة';

  @override
  String get wfPlanDropAsk => 'ترك هذه الخطة؟';

  @override
  String get wfPlanDropBody => 'لا تُسند منها خطوة بعد ذلك.';

  @override
  String get wfPlanDropped => 'تُركت الخطة';

  @override
  String get wfReview => 'المراجعة المستقلة';

  @override
  String wfReviewOf(String verdict, String by) {
    return '$verdict، راجعها $by';
  }

  @override
  String get wfReviewFault => 'نوع العيب';

  @override
  String get wfReviewMine => 'تراجعها لأنه لا يد لك فيها.';

  @override
  String get wfReviewOk => 'سليمة';

  @override
  String get wfReviewOkAsk => 'المسودة سليمة؟';

  @override
  String get wfReviewNote => 'ملاحظة، إن وُجدت';

  @override
  String get wfReviewBad => 'فيها عيب';

  @override
  String get wfReviewWhere => 'أين العيب؟';

  @override
  String get wfReviewSend => 'سجّل المراجعة';

  @override
  String get wfReviewed => 'سُجلت المراجعة';

  @override
  String get wfFaultFigure => 'رقم خاطئ';

  @override
  String get wfFaultMissing => 'ناقصة';

  @override
  String get wfFaultUnclear => 'غير واضحة';

  @override
  String get wfFaultOffTask => 'ليست المطلوب';

  @override
  String get wfFaultOther => 'غير ذلك';

  @override
  String get wfMandate => 'تفويض المالك';

  @override
  String wfMandateBy(String by) {
    return 'كتبه $by';
  }

  @override
  String wfMandateUntil(String day) {
    return 'يسري حتى $day';
  }

  @override
  String wfMandateRounds(String n, String all) {
    return 'الجولات: $n من $all';
  }

  @override
  String get wfMandateWeb => 'يُكتب التفويض في Hub على الويب.';

  @override
  String get wfMandateTake => 'اسحب التفويض';

  @override
  String wfMandateTakeTitle(String who) {
    return 'سحب تفويض $who؟ يتوقف في الحال.';
  }

  @override
  String get wfMandateWhy => 'سبب السحب';

  @override
  String get wfMandateTakeDo => 'اسحبه الآن';

  @override
  String get wfMandateTaken => 'سُحب التفويض';

  @override
  String get wfVoices => 'آراء الموظفين الرقميين';

  @override
  String get wfPapers => 'أوراق الموظفين الرقميين للاجتماع';

  @override
  String get wfVoicesNote =>
      'آراء استشارية لا تغيّر القرار ولا خياراته. وكل قول بلا دليل موسوم.';

  @override
  String get wfPapersNote => 'ما يقترحونه لا يصير قراراً حتى يقرّه إنسان.';

  @override
  String get wfVoicesNone => 'لم يُسأل أحد بعد.';

  @override
  String wfVoicesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n رأي',
      many: '$n رأياً',
      few: '$n آراء',
      two: 'رأيان',
      one: 'رأي واحد',
      zero: 'لم يُسأل أحد بعد',
    );
    return '$_temp0';
  }

  @override
  String wfPapersN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ورقة',
      many: '$n ورقة',
      few: '$n أوراق',
      two: 'ورقتان',
      one: 'ورقة واحدة',
      zero: 'لم يُسأل أحد بعد',
    );
    return '$_temp0';
  }

  @override
  String wfVoiceAsked(String q) {
    return 'السؤال: $q';
  }

  @override
  String get wfVoiceChanged => 'سُحب دليل بُني عليه هذا الرأي بعد كتابته.';

  @override
  String wfVoiceCase(int n) {
    return 'في الجولة $n من القرار';
  }

  @override
  String get wfVoiceLines => 'ما اقترحه';

  @override
  String wfVoiceLong(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'في الورقة $n سطر أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.',
      many: 'في الورقة $n سطراً أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.',
      few: 'في الورقة $n سطور أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.',
      two: 'في الورقة سطران أطول من أن يُقرّا من هنا. اكتبهما قراراً بنفسك.',
      one: 'في الورقة سطر أطول من أن يُقرّ من هنا. اكتبه قراراً بنفسك.',
    );
    return '$_temp0';
  }

  @override
  String get wfVoiceWork => 'افتح عمله';

  @override
  String get wfAdopt => 'أقرّه قراراً';

  @override
  String get wfAdoptAsk => 'إقرار هذا قراراً باسمك؟';

  @override
  String get wfAdopted => 'أُقرّ';

  @override
  String get wfAdoptDone => 'كُتب في سجل القرارات باسمك';

  @override
  String get wfVoicesAsk => 'اسأل عن رأيهم';

  @override
  String get wfPapersAsk => 'اطلب ورقة للاجتماع';

  @override
  String wfVoicesWho(int n) {
    return 'من تسأل؟ حتى $n';
  }

  @override
  String get wfVoicesQuestion => 'سؤال محدد (اختياري)';

  @override
  String get wfVoicesCap => 'سقف كلفة الجلسة كلها بالدولار';

  @override
  String get wfVoicesCapNote => 'يُقسم عليهم بالتساوي.';

  @override
  String get wfVoicesDo => 'اسألهم';

  @override
  String get wfVoicesAsked => 'أُرسل السؤال';

  @override
  String get lawChanges => 'ما تغيّر في النصوص الرسمية';

  @override
  String lawChangesWait(int n) {
    return 'ينتظر من ينظر فيه: $n';
  }

  @override
  String get lawChangesNone => 'لا تغيّر ينتظر النظر.';

  @override
  String lawChangesShown(int n, int all) {
    return 'المعروض أقدم $n من $all.';
  }

  @override
  String get lawChangesWeb =>
      'قراءة فقط. يُسجَّل النظر في التغيّر في Hub على الويب.';

  @override
  String lawChangeSeen(String day) {
    return 'رُصد في $day';
  }

  @override
  String lawChangeSince(String day) {
    return 'آخر قراءة قبله في $day';
  }

  @override
  String lawChangeGone(int n) {
    return 'ما ذهب: $n';
  }

  @override
  String lawChangeNew(int n) {
    return 'ما جدّ: $n';
  }

  @override
  String lawChangeLine(String n) {
    return 'سطر $n';
  }

  @override
  String lawChangeKept(int n, int all) {
    return 'حُفظ منها $n من $all.';
  }

  @override
  String get lawChangeRules => 'قواعد معتمدة تستند إليه';

  @override
  String get lawChangeNoRules => 'لم تستند إليه قاعدة معتمدة وقت رصده.';

  @override
  String get lawRuleWaits => 'تحتاج نظراً';

  @override
  String get lawRules => 'القواعد المعتمدة';

  @override
  String get lawRulesAbout => 'ما تقوله عن هذا الكيان';

  @override
  String lawRulesOn(String day) {
    return 'في $day';
  }

  @override
  String get lawRulesCovers => 'ما تغطّيه';

  @override
  String get lawRulesLacks => 'ما لا تغطّيه';

  @override
  String lawRulesCountry(String code) {
    return 'الدولة: $code';
  }

  @override
  String get lawRulesNone =>
      'لا قاعدة معتمدة تسري في هذا اليوم. لا يعني هذا أن لا شيء يلزم.';

  @override
  String lawRuleVersion(String rule, int n) {
    return '$rule، النسخة $n';
  }

  @override
  String lawRuleReview(String why) {
    return 'تحتاج نظراً: $why';
  }

  @override
  String get lawRuleMissing => 'ينقصنا';

  @override
  String get lawRuleUnverified => 'بُني على ما لم يُتحقَّق منه.';

  @override
  String lawRuleFrom(String day) {
    return 'تسري من $day';
  }

  @override
  String lawRuleUntil(String day) {
    return 'حتى $day';
  }

  @override
  String get lawRuleSources => 'المصادر';

  @override
  String get lawRuleQuestions => 'ما ليس في الملف';

  @override
  String get lawRuleQuestionsWeb => 'تُجاب في Hub على الويب، ويُحسب بها هناك.';

  @override
  String get wfVoicesEarlier => 'سؤالك السابق كان قد وصل، فلم يُرسل هذا.';
}
