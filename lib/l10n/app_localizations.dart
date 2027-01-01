import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'Lynomia Hub'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navMyWork.
  ///
  /// In ar, this message translates to:
  /// **'مهامي'**
  String get navMyWork;

  /// No description provided for @navDomains.
  ///
  /// In ar, this message translates to:
  /// **'المجالات'**
  String get navDomains;

  /// No description provided for @navSearch.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get navSearch;

  /// No description provided for @navAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navAccount;

  /// No description provided for @actionRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get actionConfirm;

  /// No description provided for @actionSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get actionSave;

  /// No description provided for @actionCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء'**
  String get actionCreate;

  /// No description provided for @actionEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get actionDelete;

  /// No description provided for @actionClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get actionClose;

  /// No description provided for @actionOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get actionOpen;

  /// No description provided for @actionSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get actionSend;

  /// No description provided for @actionRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get actionRefresh;

  /// No description provided for @actionLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get actionLogin;

  /// No description provided for @actionLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get actionLogout;

  /// No description provided for @actionLogoutAll.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من كل الجلسات'**
  String get actionLogoutAll;

  /// No description provided for @actionApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get actionApprove;

  /// No description provided for @actionReject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get actionReject;

  /// No description provided for @actionShowAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get actionShowAll;

  /// No description provided for @stateLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get stateLoading;

  /// No description provided for @stateEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا عناصر لعرضها'**
  String get stateEmpty;

  /// No description provided for @stateOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال بالإنترنت'**
  String get stateOffline;

  /// No description provided for @stateOfflineCached.
  ///
  /// In ar, this message translates to:
  /// **'أنت دون اتصال — تُعرض نسخة مخبأة'**
  String get stateOfflineCached;

  /// No description provided for @stateError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get stateError;

  /// No description provided for @stateSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة…'**
  String get stateSyncing;

  /// No description provided for @stateLastSynced.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String stateLastSynced(String time);

  /// No description provided for @requiresConnection.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب اتصالاً بالإنترنت'**
  String get requiresConnection;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول إلى Lynomia'**
  String get loginTitle;

  /// No description provided for @loginEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get loginPassword;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صحيحاً'**
  String get loginInvalidEmail;

  /// No description provided for @loginRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get loginRequired;

  /// No description provided for @mfaTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحقق بخطوتين'**
  String get mfaTitle;

  /// No description provided for @mfaHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق من تطبيق المصادقة'**
  String get mfaHint;

  /// No description provided for @mfaCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get mfaCode;

  /// No description provided for @mfaExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة التحدي — أعد تسجيل الدخول'**
  String get mfaExpired;

  /// No description provided for @stepUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الهوية'**
  String get stepUpTitle;

  /// No description provided for @stepUpPassword.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور للمتابعة'**
  String get stepUpPassword;

  /// No description provided for @stepUpTotp.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق الحالي للمتابعة'**
  String get stepUpTotp;

  /// No description provided for @biometricUnlockTitle.
  ///
  /// In ar, this message translates to:
  /// **'فتح Lynomia Hub'**
  String get biometricUnlockTitle;

  /// No description provided for @biometricUnlockReason.
  ///
  /// In ar, this message translates to:
  /// **'افتح القفل للوصول إلى جلستك'**
  String get biometricUnlockReason;

  /// No description provided for @biometricPrefTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفتح بالبصمة/الوجه'**
  String get biometricPrefTitle;

  /// No description provided for @biometricPrefSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل محلي على هذا الجهاز — لا يُرسل شيء للخادم'**
  String get biometricPrefSubtitle;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة — سجّل الدخول من جديد'**
  String get sessionExpired;

  /// No description provided for @sessionRevoked.
  ///
  /// In ar, this message translates to:
  /// **'جلستك لم تعد صالحة — أُبطلت من جهاز آخر أو من الإدارة'**
  String get sessionRevoked;

  /// No description provided for @accountRestricted.
  ///
  /// In ar, this message translates to:
  /// **'الحساب مقيد — راجع الإدارة'**
  String get accountRestricted;

  /// No description provided for @maintenanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'صيانة مجدولة'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In ar, this message translates to:
  /// **'الخادم في صيانة مؤقتة. حاول لاحقاً.'**
  String get maintenanceBody;

  /// No description provided for @lockdownTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل أمني'**
  String get lockdownTitle;

  /// No description provided for @lockdownBody.
  ///
  /// In ar, this message translates to:
  /// **'الدخول موقوف مؤقتاً بقرار أمني.'**
  String get lockdownBody;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث مطلوب'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق أقدم من الحد الأدنى المدعوم. حدّث للمتابعة.'**
  String get updateRequiredBody;

  /// No description provided for @updateStoreButton.
  ///
  /// In ar, this message translates to:
  /// **'فتح المتجر'**
  String get updateStoreButton;

  /// No description provided for @updateStoreNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'رابط المتجر غير مهيأ بعد — تواصل مع الدعم للحصول على الإصدار الأحدث.'**
  String get updateStoreNotConfigured;

  /// No description provided for @serverUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الوصول إلى الخادم'**
  String get serverUnavailable;

  /// No description provided for @homeAttention.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب انتباهك'**
  String get homeAttention;

  /// No description provided for @homeDue.
  ///
  /// In ar, this message translates to:
  /// **'تقترب مواعيدها'**
  String get homeDue;

  /// No description provided for @homeMyTasks.
  ///
  /// In ar, this message translates to:
  /// **'مهامي المفتوحة'**
  String get homeMyTasks;

  /// No description provided for @homeProjects.
  ///
  /// In ar, this message translates to:
  /// **'مشاريعي'**
  String get homeProjects;

  /// No description provided for @homeRecent.
  ///
  /// In ar, this message translates to:
  /// **'آخر النشاطات'**
  String get homeRecent;

  /// No description provided for @homeApprovalsPending.
  ///
  /// In ar, this message translates to:
  /// **'اعتمادات معلقة'**
  String get homeApprovalsPending;

  /// No description provided for @myWorkTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهامي'**
  String get myWorkTitle;

  /// No description provided for @myWorkTasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام المسندة إليّ'**
  String get myWorkTasks;

  /// No description provided for @myWorkApprovals.
  ///
  /// In ar, this message translates to:
  /// **'الاعتمادات'**
  String get myWorkApprovals;

  /// No description provided for @myWorkNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get myWorkNotifications;

  /// No description provided for @myWorkMessages.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل'**
  String get myWorkMessages;

  /// No description provided for @domainsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المجالات'**
  String get domainsTitle;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في كل ما تراه…'**
  String get searchHint;

  /// No description provided for @searchMinChars.
  ///
  /// In ar, this message translates to:
  /// **'أدخل حرفين على الأقل'**
  String get searchMinChars;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج مطابقة'**
  String get searchNoResults;

  /// No description provided for @accountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get accountTitle;

  /// No description provided for @accountSessions.
  ///
  /// In ar, this message translates to:
  /// **'أين حسابك مفتوح'**
  String get accountSessions;

  /// No description provided for @accountSessionCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الجلسة الحالية'**
  String get accountSessionCurrent;

  /// No description provided for @accountSessionRevoke.
  ///
  /// In ar, this message translates to:
  /// **'إبطال الجلسة'**
  String get accountSessionRevoke;

  /// No description provided for @accountContext.
  ///
  /// In ar, this message translates to:
  /// **'سياق العرض'**
  String get accountContext;

  /// No description provided for @accountContextCompany.
  ///
  /// In ar, this message translates to:
  /// **'الشركة'**
  String get accountContextCompany;

  /// No description provided for @accountContextClient.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get accountContextClient;

  /// No description provided for @accountContextAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل (بلا تضييق)'**
  String get accountContextAll;

  /// No description provided for @accountLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get accountLanguage;

  /// No description provided for @accountTheme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get accountTheme;

  /// No description provided for @accountThemeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get accountThemeSystem;

  /// No description provided for @accountThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get accountThemeLight;

  /// No description provided for @accountThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get accountThemeDark;

  /// No description provided for @accountSecurity.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get accountSecurity;

  /// No description provided for @accountNotificationPrefs.
  ///
  /// In ar, this message translates to:
  /// **'تفضيلات الإشعار'**
  String get accountNotificationPrefs;

  /// No description provided for @accountPushStatus.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات الفورية'**
  String get accountPushStatus;

  /// No description provided for @pushNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'غير مهيأة — تتطلب إعداد مزود الدفع'**
  String get pushNotConfigured;

  /// No description provided for @pushRegistered.
  ///
  /// In ar, this message translates to:
  /// **'مفعلة على هذا الجهاز'**
  String get pushRegistered;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص المطور'**
  String get diagnosticsTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل مقروءاً'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات'**
  String get notificationsEmpty;

  /// No description provided for @notificationsUnreadOnly.
  ///
  /// In ar, this message translates to:
  /// **'غير المقروء فقط'**
  String get notificationsUnreadOnly;

  /// No description provided for @messagesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا محادثات بعد'**
  String get messagesEmpty;

  /// No description provided for @messagesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة…'**
  String get messagesHint;

  /// No description provided for @messageDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت رسالة'**
  String get messageDeleted;

  /// No description provided for @commentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get commentsTitle;

  /// No description provided for @commentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تعليقات بعد'**
  String get commentsEmpty;

  /// No description provided for @commentsHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف تعليقاً…'**
  String get commentsHint;

  /// No description provided for @commentInternal.
  ///
  /// In ar, this message translates to:
  /// **'داخلي'**
  String get commentInternal;

  /// No description provided for @commentPinned.
  ///
  /// In ar, this message translates to:
  /// **'مثبت'**
  String get commentPinned;

  /// No description provided for @commentResolved.
  ///
  /// In ar, this message translates to:
  /// **'محلول'**
  String get commentResolved;

  /// No description provided for @approvalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاعتمادات'**
  String get approvalsTitle;

  /// No description provided for @approvalsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا طلبات معلقة'**
  String get approvalsEmpty;

  /// No description provided for @approvalRejectReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض (اختياري)'**
  String get approvalRejectReason;

  /// No description provided for @approvalDecided.
  ///
  /// In ar, this message translates to:
  /// **'قرارك سُجل'**
  String get approvalDecided;

  /// No description provided for @approvalStale.
  ///
  /// In ar, this message translates to:
  /// **'الطلب تقادم — تغير السجل بعد تقديمه. حدّث ثم قرر.'**
  String get approvalStale;

  /// No description provided for @approvalQueued.
  ///
  /// In ar, this message translates to:
  /// **'العملية محمية بالموافقات — صُفَّ طلبك للمعتمدين'**
  String get approvalQueued;

  /// No description provided for @approvalOpenTarget.
  ///
  /// In ar, this message translates to:
  /// **'فتح السجل الهدف'**
  String get approvalOpenTarget;

  /// No description provided for @recordTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get recordTitle;

  /// No description provided for @recordOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة'**
  String get recordOverview;

  /// No description provided for @recordFields.
  ///
  /// In ar, this message translates to:
  /// **'الحقول'**
  String get recordFields;

  /// No description provided for @recordActions.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات'**
  String get recordActions;

  /// No description provided for @recordComments.
  ///
  /// In ar, this message translates to:
  /// **'التعليقات'**
  String get recordComments;

  /// No description provided for @recordAttachments.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get recordAttachments;

  /// No description provided for @recordVersionConflictTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعارض نسخة'**
  String get recordVersionConflictTitle;

  /// No description provided for @recordVersionConflictBody.
  ///
  /// In ar, this message translates to:
  /// **'عدّل غيرك هذا السجل بعدما فتحته (نسخة الخادم {server}). حدّث ثم أعد تعديلك.'**
  String recordVersionConflictBody(String server);

  /// No description provided for @recordVersionConflictReload.
  ///
  /// In ar, this message translates to:
  /// **'تحميل نسخة الخادم'**
  String get recordVersionConflictReload;

  /// No description provided for @recordDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف السجل؟ يُنقل إلى السلة.'**
  String get recordDeleteConfirm;

  /// No description provided for @recordDeleted.
  ///
  /// In ar, this message translates to:
  /// **'نُقل إلى السلة'**
  String get recordDeleted;

  /// No description provided for @recordSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ'**
  String get recordSaved;

  /// No description provided for @recordCreated.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئ'**
  String get recordCreated;

  /// No description provided for @recordNotFound.
  ///
  /// In ar, this message translates to:
  /// **'السجل غير موجود أو خارج نطاقك'**
  String get recordNotFound;

  /// No description provided for @recordNoAccess.
  ///
  /// In ar, this message translates to:
  /// **'لا صلاحية لك هنا'**
  String get recordNoAccess;

  /// No description provided for @actionDestructiveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إجراء لا يُتراجع عنه بسهولة — متابعة؟'**
  String get actionDestructiveConfirm;

  /// No description provided for @actionNeedsApproval.
  ///
  /// In ar, this message translates to:
  /// **'سيُصفّ طلب موافقة'**
  String get actionNeedsApproval;

  /// No description provided for @actionDone.
  ///
  /// In ar, this message translates to:
  /// **'نُفذ'**
  String get actionDone;

  /// No description provided for @actionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إجراءات متاحة لحالة السجل الحالية'**
  String get actionsEmpty;

  /// No description provided for @moduleSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث في {module}…'**
  String moduleSearchHint(String module);

  /// No description provided for @moduleSort.
  ///
  /// In ar, this message translates to:
  /// **'الفرز'**
  String get moduleSort;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'حقل {field} مطلوب'**
  String fieldRequired(String field);

  /// No description provided for @fieldReadOnly.
  ///
  /// In ar, this message translates to:
  /// **'قراءة فقط'**
  String get fieldReadOnly;

  /// No description provided for @fieldSecretMasked.
  ///
  /// In ar, this message translates to:
  /// **'قيمة سرية — لا تُنسخ تلقائياً'**
  String get fieldSecretMasked;

  /// No description provided for @fieldNoValue.
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get fieldNoValue;

  /// No description provided for @fieldPickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخاً'**
  String get fieldPickDate;

  /// No description provided for @fieldPickReference.
  ///
  /// In ar, this message translates to:
  /// **'اختر من {module}'**
  String fieldPickReference(String module);

  /// No description provided for @fieldAttachmentViaTab.
  ///
  /// In ar, this message translates to:
  /// **'تُدار الملفات من تبويب المرفقات بعد الحفظ'**
  String get fieldAttachmentViaTab;

  /// No description provided for @filesUpload.
  ///
  /// In ar, this message translates to:
  /// **'رفع ملف'**
  String get filesUpload;

  /// No description provided for @filesCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get filesCamera;

  /// No description provided for @filesGallery.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة الصور'**
  String get filesGallery;

  /// No description provided for @filesDocument.
  ///
  /// In ar, this message translates to:
  /// **'المستندات'**
  String get filesDocument;

  /// No description provided for @filesUploading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الرفع {percent}٪'**
  String filesUploading(String percent);

  /// No description provided for @filesUploadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الرفع'**
  String get filesUploadFailed;

  /// No description provided for @filesUploadDone.
  ///
  /// In ar, this message translates to:
  /// **'رُفع وأُرفق'**
  String get filesUploadDone;

  /// No description provided for @filesDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get filesDownload;

  /// No description provided for @filesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مرفقات'**
  String get filesEmpty;

  /// No description provided for @scannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'الماسح'**
  String get scannerTitle;

  /// No description provided for @scannerHint.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا نحو رمز QR أو باركود'**
  String get scannerHint;

  /// No description provided for @scannerNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا سجل مطابق لهذا الرمز ضمن نطاقك'**
  String get scannerNotFound;

  /// No description provided for @trackingTitle.
  ///
  /// In ar, this message translates to:
  /// **'التتبع الميداني'**
  String get trackingTitle;

  /// No description provided for @trackingStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء التتبع'**
  String get trackingStart;

  /// No description provided for @trackingEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التتبع'**
  String get trackingEnd;

  /// No description provided for @trackingActive.
  ///
  /// In ar, this message translates to:
  /// **'جلسة تتبع نشطة'**
  String get trackingActive;

  /// No description provided for @trackingConsent.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على مشاركة موقعي أثناء هذه الجلسة الظاهرة، وتنتهي بإنهائها'**
  String get trackingConsent;

  /// No description provided for @trackingPointsSent.
  ///
  /// In ar, this message translates to:
  /// **'نقاط مرسلة: {count}'**
  String trackingPointsSent(int count);

  /// No description provided for @trackingPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مرفوض — فعّله من إعدادات النظام'**
  String get trackingPermissionDenied;

  /// No description provided for @errUnauthenticated.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غير صحيحة'**
  String get errUnauthenticated;

  /// No description provided for @errForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا صلاحية لك على هذه العملية'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In ar, this message translates to:
  /// **'غير موجود أو خارج نطاقك'**
  String get errNotFound;

  /// No description provided for @errValidation.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الحقول المعلمة'**
  String get errValidation;

  /// No description provided for @errRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة — انتظر قليلاً'**
  String get errRateLimited;

  /// No description provided for @errServer.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الخادم — حاول لاحقاً'**
  String get errServer;

  /// No description provided for @errNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال — تحقق من الشبكة'**
  String get errNetwork;

  /// No description provided for @errRequestId.
  ///
  /// In ar, this message translates to:
  /// **'معرف الطلب: {id}'**
  String errRequestId(String id);

  /// No description provided for @unreadBadge.
  ///
  /// In ar, this message translates to:
  /// **'{count} غير مقروء'**
  String unreadBadge(int count);

  /// No description provided for @pinnedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مثبتاتي'**
  String get pinnedTitle;

  /// No description provided for @webOnlyDestination.
  ///
  /// In ar, this message translates to:
  /// **'وجهة ويب — تُفتح في المتصفح'**
  String get webOnlyDestination;

  /// No description provided for @confirmLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج من هذا الجهاز؟'**
  String get confirmLogout;

  /// No description provided for @confirmLogoutAll.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من كل الأجهزة والجلسات؟'**
  String get confirmLogoutAll;

  /// No description provided for @portalTitle.
  ///
  /// In ar, this message translates to:
  /// **'بوابة العميل'**
  String get portalTitle;

  /// No description provided for @portalYourSpace.
  ///
  /// In ar, this message translates to:
  /// **'مساحتك'**
  String get portalYourSpace;

  /// No description provided for @portalEngagements.
  ///
  /// In ar, this message translates to:
  /// **'الارتباطات'**
  String get portalEngagements;

  /// No description provided for @portalProjects.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get portalProjects;

  /// No description provided for @portalDocuments.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق المشتركة'**
  String get portalDocuments;

  /// No description provided for @portalInvoices.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get portalInvoices;

  /// No description provided for @portalConversations.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات'**
  String get portalConversations;

  /// No description provided for @portalYourOrgs.
  ///
  /// In ar, this message translates to:
  /// **'منظماتك'**
  String get portalYourOrgs;

  /// No description provided for @portalEmptyWorld.
  ///
  /// In ar, this message translates to:
  /// **'لا وصول فعّالاً لحسابك بعد — تواصل مع مسؤولك لدى الشركة'**
  String get portalEmptyWorld;

  /// No description provided for @portalClientNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة لك'**
  String get portalClientNote;

  /// No description provided for @invoiceTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get invoiceTotal;

  /// No description provided for @invoicePaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get invoicePaid;

  /// No description provided for @invoiceState.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get invoiceState;

  /// No description provided for @invoiceDue.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق'**
  String get invoiceDue;

  /// No description provided for @invoiceDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get invoiceDate;

  /// No description provided for @invoiceKind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get invoiceKind;

  /// No description provided for @projectProgress.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الإنجاز'**
  String get projectProgress;

  /// No description provided for @projectStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get projectStatus;

  /// No description provided for @projectPriority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get projectPriority;

  /// No description provided for @projectStart.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البدء'**
  String get projectStart;

  /// No description provided for @projectLaunchExpected.
  ///
  /// In ar, this message translates to:
  /// **'الإطلاق المتوقع'**
  String get projectLaunchExpected;

  /// No description provided for @projectLaunchActual.
  ///
  /// In ar, this message translates to:
  /// **'الإطلاق الفعلي'**
  String get projectLaunchActual;

  /// No description provided for @projectEngagement.
  ///
  /// In ar, this message translates to:
  /// **'الارتباط'**
  String get projectEngagement;

  /// No description provided for @projectClient.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get projectClient;

  /// No description provided for @docCategory.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get docCategory;

  /// No description provided for @docNo.
  ///
  /// In ar, this message translates to:
  /// **'رقم الوثيقة'**
  String get docNo;

  /// No description provided for @docIssueDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإصدار'**
  String get docIssueDate;

  /// No description provided for @docExpiry.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء'**
  String get docExpiry;

  /// No description provided for @docRenewal.
  ///
  /// In ar, this message translates to:
  /// **'التجديد'**
  String get docRenewal;

  /// No description provided for @conversationWrite.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة…'**
  String get conversationWrite;

  /// No description provided for @conversationEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا رسائل بعد'**
  String get conversationEmpty;

  /// No description provided for @activationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get activationTitle;

  /// No description provided for @activationIntro.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ كلمة مرورك لحساب {email}'**
  String activationIntro(String email);

  /// No description provided for @activationOtp.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق (٦ أرقام)'**
  String get activationOtp;

  /// No description provided for @activationPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get activationPassword;

  /// No description provided for @activationPasswordConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get activationPasswordConfirm;

  /// No description provided for @activationSubmit.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الحساب'**
  String get activationSubmit;

  /// No description provided for @activationExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية رابط التفعيل — اطلب دعوة جديدة من مسؤولك لدى الشركة'**
  String get activationExpired;

  /// No description provided for @activationDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل حسابك — سجّل الدخول بكلمة مرورك الجديدة'**
  String get activationDone;

  /// No description provided for @activationPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get activationPasswordMismatch;

  /// No description provided for @membersTitle.
  ///
  /// In ar, this message translates to:
  /// **'أعضاء العميل'**
  String get membersTitle;

  /// No description provided for @membersInvite.
  ///
  /// In ar, this message translates to:
  /// **'دعوة عضو'**
  String get membersInvite;

  /// No description provided for @membersEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get membersEmail;

  /// No description provided for @membersNameOptional.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (اختياري)'**
  String get membersNameOptional;

  /// No description provided for @membersRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get membersRole;

  /// No description provided for @membersRevoke.
  ///
  /// In ar, this message translates to:
  /// **'سحب الوصول'**
  String get membersRevoke;

  /// No description provided for @membersRevokeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أتريد سحب وصول هذا العضو؟ يسري التعليق فوراً.'**
  String get membersRevokeConfirm;

  /// No description provided for @membersChangeRole.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الدور'**
  String get membersChangeRole;

  /// No description provided for @membersInviteSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت الدعوة برسالة تفعيل — لا كلمة سر تُرسل أبداً'**
  String get membersInviteSent;

  /// No description provided for @membersStatusInvited.
  ///
  /// In ar, this message translates to:
  /// **'مدعو'**
  String get membersStatusInvited;

  /// No description provided for @membersStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'فعّال'**
  String get membersStatusActive;

  /// No description provided for @membersStatusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'معلَّق'**
  String get membersStatusSuspended;

  /// No description provided for @membersActivatedYes.
  ///
  /// In ar, this message translates to:
  /// **'فعّل حسابه'**
  String get membersActivatedYes;

  /// No description provided for @membersActivatedNo.
  ///
  /// In ar, this message translates to:
  /// **'لم يفعّل حسابه بعد'**
  String get membersActivatedNo;

  /// No description provided for @roleOwner.
  ///
  /// In ar, this message translates to:
  /// **'مالك'**
  String get roleOwner;

  /// No description provided for @roleLead.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول رئيسي'**
  String get roleLead;

  /// No description provided for @roleTechnical.
  ///
  /// In ar, this message translates to:
  /// **'تقني'**
  String get roleTechnical;

  /// No description provided for @roleFinance.
  ///
  /// In ar, this message translates to:
  /// **'مالي'**
  String get roleFinance;

  /// No description provided for @roleViewer.
  ///
  /// In ar, this message translates to:
  /// **'مشاهد'**
  String get roleViewer;

  /// No description provided for @homeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTurn.
  ///
  /// In ar, this message translates to:
  /// **'الدور عليك'**
  String get homeTurn;

  /// No description provided for @homeTurnCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} تنتظر منك'**
  String homeTurnCount(int n);

  /// No description provided for @homeLateCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} متأخرة'**
  String homeLateCount(int n);

  /// No description provided for @homeClear.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء ينتظرك الآن'**
  String get homeClear;

  /// No description provided for @homeClearHint.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر هنا كل طلب أو مهمة يأتي دورك فيها'**
  String get homeClearHint;

  /// No description provided for @homeNumbers.
  ///
  /// In ar, this message translates to:
  /// **'المنشأة الآن'**
  String get homeNumbers;

  /// No description provided for @homeNewWeek.
  ///
  /// In ar, this message translates to:
  /// **'{n} هذا الأسبوع'**
  String homeNewWeek(int n);

  /// No description provided for @homeAutomation.
  ///
  /// In ar, this message translates to:
  /// **'الأتمتة خلال 14 يوماً'**
  String get homeAutomation;

  /// No description provided for @homeAutomationRuns.
  ///
  /// In ar, this message translates to:
  /// **'{n} تنفيذ'**
  String homeAutomationRuns(int n);

  /// No description provided for @homeAutomationFailed.
  ///
  /// In ar, this message translates to:
  /// **'{n} فشلت'**
  String homeAutomationFailed(int n);

  /// No description provided for @homeTasksByStatus.
  ///
  /// In ar, this message translates to:
  /// **'المهام حسب الحالة'**
  String get homeTasksByStatus;

  /// No description provided for @dayRuns.
  ///
  /// In ar, this message translates to:
  /// **'{day}: {n} نجحت، {m} فشلت'**
  String dayRuns(String day, int n, int m);

  /// No description provided for @centersTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراكز التشغيل'**
  String get centersTitle;

  /// No description provided for @toolsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدواتي'**
  String get toolsTitle;

  /// No description provided for @flowsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسارات'**
  String get flowsTitle;

  /// No description provided for @flowsAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي يعمل وحده وما الذي تعطل'**
  String get flowsAbout;

  /// No description provided for @flowsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مسارات بهذا الترشيح'**
  String get flowsEmpty;

  /// No description provided for @flowsAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get flowsAll;

  /// No description provided for @flowsOn.
  ///
  /// In ar, this message translates to:
  /// **'تعمل'**
  String get flowsOn;

  /// No description provided for @flowsOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقفة'**
  String get flowsOff;

  /// No description provided for @flowsSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم المسار'**
  String get flowsSearch;

  /// No description provided for @flowTrigger.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ حين'**
  String get flowTrigger;

  /// No description provided for @flowCondition.
  ///
  /// In ar, this message translates to:
  /// **'بشرط'**
  String get flowCondition;

  /// No description provided for @flowRuns.
  ///
  /// In ar, this message translates to:
  /// **'سجل التنفيذ'**
  String get flowRuns;

  /// No description provided for @flowRunsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم ينفذ هذا المسار بعد'**
  String get flowRunsEmpty;

  /// No description provided for @flowEnable.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل المسار'**
  String get flowEnable;

  /// No description provided for @flowDisable.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المسار'**
  String get flowDisable;

  /// No description provided for @flowDisableBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يُنفذ عند الأحداث القادمة حتى تعيد تشغيله. ما نُفذ لا يتراجع.'**
  String get flowDisableBody;

  /// No description provided for @flowEnabledDone.
  ///
  /// In ar, this message translates to:
  /// **'المسار يعمل'**
  String get flowEnabledDone;

  /// No description provided for @flowDisabledDone.
  ///
  /// In ar, this message translates to:
  /// **'المسار متوقف'**
  String get flowDisabledDone;

  /// No description provided for @flowRecent.
  ///
  /// In ar, this message translates to:
  /// **'آخر {n} تنفيذ'**
  String flowRecent(int n);

  /// No description provided for @flowOpenRecord.
  ///
  /// In ar, this message translates to:
  /// **'فتح السجل'**
  String get flowOpenRecord;

  /// No description provided for @flowNever.
  ///
  /// In ar, this message translates to:
  /// **'لم ينفذ'**
  String get flowNever;

  /// No description provided for @loadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get loadMore;

  /// No description provided for @kpisTitle.
  ///
  /// In ar, this message translates to:
  /// **'المؤشرات'**
  String get kpisTitle;

  /// No description provided for @kpisAbout.
  ///
  /// In ar, this message translates to:
  /// **'القيمة والهدف والاتجاه'**
  String get kpisAbout;

  /// No description provided for @kpisEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مؤشرات في نطاقك'**
  String get kpisEmpty;

  /// No description provided for @kpiTarget.
  ///
  /// In ar, this message translates to:
  /// **'الهدف {value}'**
  String kpiTarget(String value);

  /// No description provided for @kpiOwner.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول {name}'**
  String kpiOwner(String name);

  /// No description provided for @kpiOnTrack.
  ///
  /// In ar, this message translates to:
  /// **'على الهدف'**
  String get kpiOnTrack;

  /// No description provided for @kpiWarn.
  ///
  /// In ar, this message translates to:
  /// **'قريبة منه'**
  String get kpiWarn;

  /// No description provided for @kpiOff.
  ///
  /// In ar, this message translates to:
  /// **'بعيدة عنه'**
  String get kpiOff;

  /// No description provided for @kpiNoData.
  ///
  /// In ar, this message translates to:
  /// **'بلا قراءة'**
  String get kpiNoData;

  /// No description provided for @integrationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التكاملات'**
  String get integrationsTitle;

  /// No description provided for @integrationsAbout.
  ///
  /// In ar, this message translates to:
  /// **'حالة كل وصلة وآخر مزامنة'**
  String get integrationsAbout;

  /// No description provided for @integrationLastOk.
  ///
  /// In ar, this message translates to:
  /// **'آخر نجاح {time}'**
  String integrationLastOk(String time);

  /// No description provided for @integrationLastFail.
  ///
  /// In ar, this message translates to:
  /// **'آخر فشل {time}'**
  String integrationLastFail(String time);

  /// No description provided for @securityTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز الأمن'**
  String get securityTitle;

  /// No description provided for @securityAbout.
  ///
  /// In ar, this message translates to:
  /// **'الفحوص والتجميد والجلسات الحية'**
  String get securityAbout;

  /// No description provided for @securityScore.
  ///
  /// In ar, this message translates to:
  /// **'درجة الوضع الأمني {n} من 100'**
  String securityScore(int n);

  /// No description provided for @securityChecks.
  ///
  /// In ar, this message translates to:
  /// **'الفحوص'**
  String get securityChecks;

  /// No description provided for @securityFix.
  ///
  /// In ar, this message translates to:
  /// **'الحل'**
  String get securityFix;

  /// No description provided for @securityFreezes.
  ///
  /// In ar, this message translates to:
  /// **'التجميد الفوري'**
  String get securityFreezes;

  /// No description provided for @securityFreezeBody.
  ///
  /// In ar, this message translates to:
  /// **'يسري فوراً على كل المستخدمين حتى ترفعه.'**
  String get securityFreezeBody;

  /// No description provided for @securityFreeze.
  ///
  /// In ar, this message translates to:
  /// **'تجميد'**
  String get securityFreeze;

  /// No description provided for @securityUnfreeze.
  ///
  /// In ar, this message translates to:
  /// **'رفع التجميد'**
  String get securityUnfreeze;

  /// No description provided for @securityFrozen.
  ///
  /// In ar, this message translates to:
  /// **'مجمد'**
  String get securityFrozen;

  /// No description provided for @securityRunning.
  ///
  /// In ar, this message translates to:
  /// **'يعمل'**
  String get securityRunning;

  /// No description provided for @securitySessions.
  ///
  /// In ar, this message translates to:
  /// **'الجلسات'**
  String get securitySessions;

  /// No description provided for @securityLive.
  ///
  /// In ar, this message translates to:
  /// **'حية الآن'**
  String get securityLive;

  /// No description provided for @securityRevokeBody.
  ///
  /// In ar, this message translates to:
  /// **'يُطرد هذا الجهاز فوراً ويحتاج دخولاً جديداً.'**
  String get securityRevokeBody;

  /// No description provided for @securityRevoked.
  ///
  /// In ar, this message translates to:
  /// **'أُبطلت الجلسة'**
  String get securityRevoked;

  /// No description provided for @activityTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل النشاط'**
  String get activityTitle;

  /// No description provided for @activityAbout.
  ///
  /// In ar, this message translates to:
  /// **'من فعل ماذا ومتى'**
  String get activityAbout;

  /// No description provided for @teamTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفريق'**
  String get teamTitle;

  /// No description provided for @teamAbout.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام ومن يحتاج انتباهاً'**
  String get teamAbout;

  /// No description provided for @teamAlerts.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباهك'**
  String get teamAlerts;

  /// No description provided for @teamMembers.
  ///
  /// In ar, this message translates to:
  /// **'{n} عضو'**
  String teamMembers(int n);

  /// No description provided for @teamManager.
  ///
  /// In ar, this message translates to:
  /// **'المدير {name}'**
  String teamManager(String name);

  /// No description provided for @workdayTitle.
  ///
  /// In ar, this message translates to:
  /// **'يوم العمل'**
  String get workdayTitle;

  /// No description provided for @workdayAbout.
  ///
  /// In ar, this message translates to:
  /// **'الحضور والتقرير اليومي'**
  String get workdayAbout;

  /// No description provided for @workdayCheckIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get workdayCheckIn;

  /// No description provided for @workdayCheckOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الانصراف'**
  String get workdayCheckOut;

  /// No description provided for @workdayMode.
  ///
  /// In ar, this message translates to:
  /// **'أين تعمل اليوم؟'**
  String get workdayMode;

  /// No description provided for @workdayShareLocation.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق موقعي مع التسجيل'**
  String get workdayShareLocation;

  /// No description provided for @workdayIn.
  ///
  /// In ar, this message translates to:
  /// **'حضرت {time}'**
  String workdayIn(String time);

  /// No description provided for @workdayOut.
  ///
  /// In ar, this message translates to:
  /// **'انصرفت {time}'**
  String workdayOut(String time);

  /// No description provided for @workdayNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجل حضورك بعد'**
  String get workdayNotYet;

  /// No description provided for @workdayNoProfile.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مربوط بملف موظف، فلا حضور يُسجل عليه. اطلب الربط من الموارد البشرية.'**
  String get workdayNoProfile;

  /// No description provided for @workdayReport.
  ///
  /// In ar, this message translates to:
  /// **'التقرير اليومي'**
  String get workdayReport;

  /// No description provided for @workdayReportNeeded.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب منك اليوم'**
  String get workdayReportNeeded;

  /// No description provided for @workdayReportSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل'**
  String get workdayReportSent;

  /// No description provided for @workdayReportWrite.
  ///
  /// In ar, this message translates to:
  /// **'كتابة التقرير'**
  String get workdayReportWrite;

  /// No description provided for @workdayReportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تكتب شيئاً لهذا اليوم بعد'**
  String get workdayReportEmpty;

  /// No description provided for @workdayDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد {time}'**
  String workdayDeadline(String time);

  /// No description provided for @workdayPast.
  ///
  /// In ar, this message translates to:
  /// **'فات الموعد'**
  String get workdayPast;

  /// No description provided for @workdayHours.
  ///
  /// In ar, this message translates to:
  /// **'{value} ساعة'**
  String workdayHours(String value);

  /// No description provided for @workdayChecked.
  ///
  /// In ar, this message translates to:
  /// **'سُجل'**
  String get workdayChecked;

  /// No description provided for @reportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقارير الفريق'**
  String get reportsTitle;

  /// No description provided for @reportsAbout.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة ما أُنجز اليوم'**
  String get reportsAbout;

  /// No description provided for @reportsMine.
  ///
  /// In ar, this message translates to:
  /// **'تقاريري'**
  String get reportsMine;

  /// No description provided for @reportsTeam.
  ///
  /// In ar, this message translates to:
  /// **'الفريق'**
  String get reportsTeam;

  /// No description provided for @reportsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تقارير لهذا اليوم'**
  String get reportsEmpty;

  /// No description provided for @reportsMissing.
  ///
  /// In ar, this message translates to:
  /// **'{n} لم يرسلوا'**
  String reportsMissing(int n);

  /// No description provided for @reportsAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get reportsAccept;

  /// No description provided for @reportsRevise.
  ///
  /// In ar, this message translates to:
  /// **'طلب تعديل'**
  String get reportsRevise;

  /// No description provided for @reportsReopen.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح'**
  String get reportsReopen;

  /// No description provided for @reportsFeedback.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي يحتاج تعديلاً؟'**
  String get reportsFeedback;

  /// No description provided for @reportsReviewed.
  ///
  /// In ar, this message translates to:
  /// **'سُجلت المراجعة'**
  String get reportsReviewed;

  /// No description provided for @reportsNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get reportsNext;

  /// No description provided for @reportsProblems.
  ///
  /// In ar, this message translates to:
  /// **'العوائق'**
  String get reportsProblems;

  /// No description provided for @agendaTitle.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد'**
  String get agendaTitle;

  /// No description provided for @agendaAbout.
  ///
  /// In ar, this message translates to:
  /// **'كل تاريخ في السجلات على يومه'**
  String get agendaAbout;

  /// No description provided for @agendaCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get agendaCalendar;

  /// No description provided for @agendaAlerts.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي قريباً'**
  String get agendaAlerts;

  /// No description provided for @agendaDayEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مواعيد في هذا اليوم'**
  String get agendaDayEmpty;

  /// No description provided for @agendaLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get agendaLate;

  /// No description provided for @agendaWeek.
  ///
  /// In ar, this message translates to:
  /// **'خلال أسبوع'**
  String get agendaWeek;

  /// No description provided for @agendaMonth.
  ///
  /// In ar, this message translates to:
  /// **'خلال شهر'**
  String get agendaMonth;

  /// No description provided for @agendaAlertsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء ينتهي قريباً'**
  String get agendaAlertsEmpty;

  /// No description provided for @daysLeft.
  ///
  /// In ar, this message translates to:
  /// **'بعد {n, plural, one{يوم} two{يومين} few{{n} أيام} many{{n} يوماً} other{{n} يوم}}'**
  String daysLeft(int n);

  /// No description provided for @daysLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {n, plural, one{يوماً} two{يومين} few{{n} أيام} many{{n} يوماً} other{{n} يوم}}'**
  String daysLate(int n);

  /// No description provided for @dueToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get dueToday;

  /// No description provided for @custodyTitle.
  ///
  /// In ar, this message translates to:
  /// **'عهدتي ووثائقي'**
  String get custodyTitle;

  /// No description provided for @custodyAbout.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة المسلمة إليك ووثائقك'**
  String get custodyAbout;

  /// No description provided for @custodyAssets.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة'**
  String get custodyAssets;

  /// No description provided for @custodyDocs.
  ///
  /// In ar, this message translates to:
  /// **'الوثائق'**
  String get custodyDocs;

  /// No description provided for @custodyEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا عهدة مسجلة عليك'**
  String get custodyEmpty;

  /// No description provided for @custodyDocsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا وثائق في ملفك'**
  String get custodyDocsEmpty;

  /// No description provided for @custodyPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار إقرارك بالاستلام'**
  String get custodyPending;

  /// No description provided for @custodyAck.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستلام'**
  String get custodyAck;

  /// No description provided for @custodyAcked.
  ///
  /// In ar, this message translates to:
  /// **'سُجل استلامك'**
  String get custodyAcked;

  /// No description provided for @custodyHandover.
  ///
  /// In ar, this message translates to:
  /// **'تسليم لموظف آخر'**
  String get custodyHandover;

  /// No description provided for @custodyRecover.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع العهدة'**
  String get custodyRecover;

  /// No description provided for @custodyTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى من؟'**
  String get custodyTo;

  /// No description provided for @custodyNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get custodyNote;

  /// No description provided for @inventoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجرد'**
  String get inventoryTitle;

  /// No description provided for @inventoryAbout.
  ///
  /// In ar, this message translates to:
  /// **'مسح الأصول ومطابقتها'**
  String get inventoryAbout;

  /// No description provided for @inventoryStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء جرد جديد'**
  String get inventoryStart;

  /// No description provided for @inventoryStartBody.
  ///
  /// In ar, this message translates to:
  /// **'تُجمد قائمة الأصول الحالية لتُطابق بما تمسحه.'**
  String get inventoryStartBody;

  /// No description provided for @inventoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا جلسات جرد بعد'**
  String get inventoryEmpty;

  /// No description provided for @inventoryScan.
  ///
  /// In ar, this message translates to:
  /// **'مسح أصل'**
  String get inventoryScan;

  /// No description provided for @inventoryCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الأصل'**
  String get inventoryCode;

  /// No description provided for @inventoryReconcile.
  ///
  /// In ar, this message translates to:
  /// **'مطابقة'**
  String get inventoryReconcile;

  /// No description provided for @inventoryClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الجلسة'**
  String get inventoryClose;

  /// No description provided for @inventoryCloseBody.
  ///
  /// In ar, this message translates to:
  /// **'تُقفل النتيجة ولا تُقبل مسحات بعدها.'**
  String get inventoryCloseBody;

  /// No description provided for @inventoryBy.
  ///
  /// In ar, this message translates to:
  /// **'بدأها {name}'**
  String inventoryBy(String name);

  /// No description provided for @inventoryCounts.
  ///
  /// In ar, this message translates to:
  /// **'{n} أصل، {m} مسحة'**
  String inventoryCounts(int n, int m);

  /// No description provided for @askTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسأل Hub'**
  String get askTitle;

  /// No description provided for @askAbout.
  ///
  /// In ar, this message translates to:
  /// **'إجابة من بياناتك بصلاحياتك'**
  String get askAbout;

  /// No description provided for @askHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك…'**
  String get askHint;

  /// No description provided for @askEmpty.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن أي شيء تراه في النظام'**
  String get askEmpty;

  /// No description provided for @askEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: ما الفواتير المتأخرة هذا الشهر؟'**
  String get askEmptyHint;

  /// No description provided for @askSources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get askSources;

  /// No description provided for @askThreads.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات السابقة'**
  String get askThreads;

  /// No description provided for @askNew.
  ///
  /// In ar, this message translates to:
  /// **'سؤال جديد'**
  String get askNew;

  /// No description provided for @askThinking.
  ///
  /// In ar, this message translates to:
  /// **'يبحث في بياناتك…'**
  String get askThinking;

  /// No description provided for @askDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف المحادثة'**
  String get askDelete;

  /// No description provided for @channelsTitle.
  ///
  /// In ar, this message translates to:
  /// **'القنوات'**
  String get channelsTitle;

  /// No description provided for @channelsDirect.
  ///
  /// In ar, this message translates to:
  /// **'المباشرة'**
  String get channelsDirect;

  /// No description provided for @channelsAll.
  ///
  /// In ar, this message translates to:
  /// **'القنوات والمجموعات'**
  String get channelsAll;

  /// No description provided for @channelsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لست في أي قناة بعد'**
  String get channelsEmpty;

  /// No description provided for @channelsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'انضم إلى قناة من الدليل أو أنشئ واحدة'**
  String get channelsEmptyHint;

  /// No description provided for @channelsDirectory.
  ///
  /// In ar, this message translates to:
  /// **'دليل القنوات'**
  String get channelsDirectory;

  /// No description provided for @channelsDirectoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا قنوات متاحة للانضمام'**
  String get channelsDirectoryEmpty;

  /// No description provided for @channelsJoin.
  ///
  /// In ar, this message translates to:
  /// **'انضمام'**
  String get channelsJoin;

  /// No description provided for @channelsJoined.
  ///
  /// In ar, this message translates to:
  /// **'انضممت'**
  String get channelsJoined;

  /// No description provided for @channelsNew.
  ///
  /// In ar, this message translates to:
  /// **'قناة جديدة'**
  String get channelsNew;

  /// No description provided for @channelsNewGroup.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة جديدة'**
  String get channelsNewGroup;

  /// No description provided for @channelsName.
  ///
  /// In ar, this message translates to:
  /// **'اسم القناة'**
  String get channelsName;

  /// No description provided for @channelsPrivate.
  ///
  /// In ar, this message translates to:
  /// **'خاصة بمن أدعوهم'**
  String get channelsPrivate;

  /// No description provided for @channelsMembers.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get channelsMembers;

  /// No description provided for @channelsAddMember.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عضو'**
  String get channelsAddMember;

  /// No description provided for @channelsRemoveMember.
  ///
  /// In ar, this message translates to:
  /// **'إزالة العضو'**
  String get channelsRemoveMember;

  /// No description provided for @channelsRemoveBody.
  ///
  /// In ar, this message translates to:
  /// **'يفقد الوصول إلى القناة فوراً.'**
  String get channelsRemoveBody;

  /// No description provided for @channelsNotify.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get channelsNotify;

  /// No description provided for @channelsNotifyAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الرسائل'**
  String get channelsNotifyAll;

  /// No description provided for @channelsNotifyMentions.
  ///
  /// In ar, this message translates to:
  /// **'الإشارات فقط'**
  String get channelsNotifyMentions;

  /// No description provided for @channelsNotifyMuted.
  ///
  /// In ar, this message translates to:
  /// **'كتم'**
  String get channelsNotifyMuted;

  /// No description provided for @channelsFavorite.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت أعلى القائمة'**
  String get channelsFavorite;

  /// No description provided for @channelsArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة القناة'**
  String get channelsArchive;

  /// No description provided for @channelsArchiveBody.
  ///
  /// In ar, this message translates to:
  /// **'تختفي من قوائم الأعضاء ويبقى محتواها محفوظاً.'**
  String get channelsArchiveBody;

  /// No description provided for @channelsLeave.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة المجموعة'**
  String get channelsLeave;

  /// No description provided for @channelsPeople.
  ///
  /// In ar, this message translates to:
  /// **'اختر الأشخاص'**
  String get channelsPeople;

  /// No description provided for @channelsFirstMessage.
  ///
  /// In ar, this message translates to:
  /// **'أول رسالة'**
  String get channelsFirstMessage;

  /// No description provided for @channelsStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء المجموعة'**
  String get channelsStart;

  /// No description provided for @channelsReadOnly.
  ///
  /// In ar, this message translates to:
  /// **'القراءة فقط في هذه القناة'**
  String get channelsReadOnly;

  /// No description provided for @messageNew.
  ///
  /// In ar, this message translates to:
  /// **'رسالة جديدة'**
  String get messageNew;

  /// No description provided for @messageEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الرسالة'**
  String get messageEdit;

  /// No description provided for @messageEdited.
  ///
  /// In ar, this message translates to:
  /// **'معدلة'**
  String get messageEdited;

  /// No description provided for @messageDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الرسالة'**
  String get messageDelete;

  /// No description provided for @messageDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'يبقى مكانها أثر «حُذفت رسالة».'**
  String get messageDeleteBody;

  /// No description provided for @messageCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get messageCopy;

  /// No description provided for @messageCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ النص'**
  String get messageCopied;

  /// No description provided for @messageSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ للرجوع إليها'**
  String get messageSave;

  /// No description provided for @messageSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت'**
  String get messageSaved;

  /// No description provided for @messageReply.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get messageReply;

  /// No description provided for @messageTyping.
  ///
  /// In ar, this message translates to:
  /// **'{name} يكتب…'**
  String messageTyping(String name);

  /// No description provided for @messageRead.
  ///
  /// In ar, this message translates to:
  /// **'قُرئت'**
  String get messageRead;

  /// No description provided for @savedTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظات'**
  String get savedTitle;

  /// No description provided for @savedAbout.
  ///
  /// In ar, this message translates to:
  /// **'رسائل وتعليقات حفظتها للرجوع إليها'**
  String get savedAbout;

  /// No description provided for @savedEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ شيئاً بعد'**
  String get savedEmpty;

  /// No description provided for @savedEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولاً على أي رسالة ثم «حفظ للرجوع إليها»'**
  String get savedEmptyHint;

  /// No description provided for @savedRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من المحفوظات'**
  String get savedRemove;

  /// No description provided for @savedGone.
  ///
  /// In ar, this message translates to:
  /// **'لم تعد متاحة لك'**
  String get savedGone;

  /// No description provided for @commentPin.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت'**
  String get commentPin;

  /// No description provided for @commentUnpin.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التثبيت'**
  String get commentUnpin;

  /// No description provided for @commentResolve.
  ///
  /// In ar, this message translates to:
  /// **'تعليم كمحلول'**
  String get commentResolve;

  /// No description provided for @commentReopen.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح'**
  String get commentReopen;

  /// No description provided for @commentToTask.
  ///
  /// In ar, this message translates to:
  /// **'تحويل إلى مهمة'**
  String get commentToTask;

  /// No description provided for @commentToTaskDone.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت المهمة'**
  String get commentToTaskDone;

  /// No description provided for @commentInternalToggle.
  ///
  /// In ar, this message translates to:
  /// **'داخلي (لا يراه العميل)'**
  String get commentInternalToggle;

  /// No description provided for @commentReplyTo.
  ///
  /// In ar, this message translates to:
  /// **'رد على {name}'**
  String commentReplyTo(String name);

  /// No description provided for @searchRecords.
  ///
  /// In ar, this message translates to:
  /// **'السجلات'**
  String get searchRecords;

  /// No description provided for @searchMessages.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل'**
  String get searchMessages;

  /// No description provided for @searchIntro.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في كل ما تراه'**
  String get searchIntro;

  /// No description provided for @searchIntroHint.
  ///
  /// In ar, this message translates to:
  /// **'سجلات، أسماء، أرقام، ورسائل'**
  String get searchIntroHint;

  /// No description provided for @searchTryOther.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة أقصر أو رقماً'**
  String get searchTryOther;

  /// No description provided for @recordEmptyFields.
  ///
  /// In ar, this message translates to:
  /// **'حقول فارغة ({n})'**
  String recordEmptyFields(int n);

  /// No description provided for @recordStage.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة'**
  String get recordStage;

  /// No description provided for @recordNext.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة التالية'**
  String get recordNext;

  /// No description provided for @recordHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل النسخ'**
  String get recordHistory;

  /// No description provided for @recordVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة {n}'**
  String recordVersion(int n);

  /// No description provided for @recordVersionCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get recordVersionCurrent;

  /// No description provided for @recordRestoreVersion.
  ///
  /// In ar, this message translates to:
  /// **'استعادة هذه النسخة'**
  String get recordRestoreVersion;

  /// No description provided for @recordRestoreBody.
  ///
  /// In ar, this message translates to:
  /// **'تعود قيم الحقول كما كانت فيها، وتُسجل نسخة جديدة.'**
  String get recordRestoreBody;

  /// No description provided for @recordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر: {fields}'**
  String recordChanged(String fields);

  /// No description provided for @recordMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get recordMore;

  /// No description provided for @recordShareLink.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get recordShareLink;

  /// No description provided for @recordShareDone.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ الرابط'**
  String get recordShareDone;

  /// No description provided for @leaveApprove.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة على الإجازة'**
  String get leaveApprove;

  /// No description provided for @leaveReject.
  ///
  /// In ar, this message translates to:
  /// **'رفض الإجازة'**
  String get leaveReject;

  /// No description provided for @leaveReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get leaveReason;

  /// No description provided for @payTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get payTitle;

  /// No description provided for @payAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get payAmount;

  /// No description provided for @payRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي {value}'**
  String payRemaining(String value);

  /// No description provided for @payBank.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get payBank;

  /// No description provided for @payDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get payDate;

  /// No description provided for @payRef.
  ///
  /// In ar, this message translates to:
  /// **'المرجع (اختياري)'**
  String get payRef;

  /// No description provided for @payDone.
  ///
  /// In ar, this message translates to:
  /// **'سُجلت الدفعة'**
  String get payDone;

  /// No description provided for @payTooMuch.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من المتبقي'**
  String get payTooMuch;

  /// No description provided for @payInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً'**
  String get payInvalid;

  /// No description provided for @quoteSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال العرض'**
  String get quoteSend;

  /// No description provided for @quoteAccept.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل قبول العرض'**
  String get quoteAccept;

  /// No description provided for @purchaseReceive.
  ///
  /// In ar, this message translates to:
  /// **'استلام المشتريات'**
  String get purchaseReceive;

  /// No description provided for @listCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} سجل'**
  String listCount(int n);

  /// No description provided for @listFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الحالات'**
  String get listFilterAll;

  /// No description provided for @listEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا سجلات هنا بعد'**
  String get listEmpty;

  /// No description provided for @listEmptyFilter.
  ///
  /// In ar, this message translates to:
  /// **'لا سجلات بهذا الترشيح'**
  String get listEmptyFilter;

  /// No description provided for @listNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث أولاً'**
  String get listNewest;

  /// No description provided for @formDiscardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل ما كتبته؟'**
  String get formDiscardTitle;

  /// No description provided for @formDiscardBody.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحفظ تعديلاتك بعد.'**
  String get formDiscardBody;

  /// No description provided for @formDiscard.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get formDiscard;

  /// No description provided for @formKeep.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التحرير'**
  String get formKeep;

  /// No description provided for @formRequired.
  ///
  /// In ar, this message translates to:
  /// **'الأساسية'**
  String get formRequired;

  /// No description provided for @formMore.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل إضافية ({n})'**
  String formMore(int n);

  /// No description provided for @approvalWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار قرارك'**
  String get approvalWaiting;

  /// No description provided for @approvalPath.
  ///
  /// In ar, this message translates to:
  /// **'مسار الطلب'**
  String get approvalPath;

  /// No description provided for @approvalRequested.
  ///
  /// In ar, this message translates to:
  /// **'طلبه {name}'**
  String approvalRequested(String name);

  /// No description provided for @approvalSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'قُدم الطلب'**
  String get approvalSubmitted;

  /// No description provided for @approvalDecision.
  ///
  /// In ar, this message translates to:
  /// **'القرار'**
  String get approvalDecision;

  /// No description provided for @approvalNoTurn.
  ///
  /// In ar, this message translates to:
  /// **'القرار ليس لك في هذا الطلب'**
  String get approvalNoTurn;

  /// No description provided for @filesOnRecord.
  ///
  /// In ar, this message translates to:
  /// **'على هذا السجل'**
  String get filesOnRecord;

  /// No description provided for @filesDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الملف'**
  String get filesDelete;

  /// No description provided for @filesDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف من السجل ولا يمكن تنزيله بعدها.'**
  String get filesDeleteBody;

  /// No description provided for @filesDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف الملف'**
  String get filesDeleted;

  /// No description provided for @filesOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الملف'**
  String get filesOpenFailed;

  /// No description provided for @filesScanPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الفحص'**
  String get filesScanPending;

  /// No description provided for @filesInfected.
  ///
  /// In ar, this message translates to:
  /// **'محجوب: ملف مصاب'**
  String get filesInfected;

  /// No description provided for @ticketsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الدعم'**
  String get ticketsTitle;

  /// No description provided for @ticketsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا طلبات دعم بعد'**
  String get ticketsEmpty;

  /// No description provided for @ticketsNew.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get ticketsNew;

  /// No description provided for @ticketsSubject.
  ///
  /// In ar, this message translates to:
  /// **'الموضوع'**
  String get ticketsSubject;

  /// No description provided for @ticketsBody.
  ///
  /// In ar, this message translates to:
  /// **'صف ما حدث'**
  String get ticketsBody;

  /// No description provided for @ticketsPriority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get ticketsPriority;

  /// No description provided for @ticketsSent.
  ///
  /// In ar, this message translates to:
  /// **'وصل طلبك'**
  String get ticketsSent;

  /// No description provided for @ticketsReply.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رداً…'**
  String get ticketsReply;

  /// No description provided for @ticketsDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'لديك طلب مشابه مفتوح'**
  String get ticketsDuplicate;

  /// No description provided for @ticketsSendAnyway.
  ///
  /// In ar, this message translates to:
  /// **'إرسال كطلب مختلف'**
  String get ticketsSendAnyway;

  /// No description provided for @sessionsOther.
  ///
  /// In ar, this message translates to:
  /// **'أجهزة أخرى'**
  String get sessionsOther;

  /// No description provided for @timeNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get timeNow;

  /// No description provided for @timeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'قبل {n} د'**
  String timeMinutes(int n);

  /// No description provided for @timeHours.
  ///
  /// In ar, this message translates to:
  /// **'قبل {n} س'**
  String timeHours(int n);

  /// No description provided for @timeDays.
  ///
  /// In ar, this message translates to:
  /// **'قبل {n} ي'**
  String timeDays(int n);

  /// No description provided for @launchPreparing.
  ///
  /// In ar, this message translates to:
  /// **'نجهز مساحتك'**
  String get launchPreparing;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'العمليات والأتمتة في مكان واحد'**
  String get loginSubtitle;

  /// No description provided for @loginShowPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get loginShowPassword;

  /// No description provided for @domainItems.
  ///
  /// In ar, this message translates to:
  /// **'{n} وجهة'**
  String domainItems(int n);

  /// No description provided for @webOpen.
  ///
  /// In ar, this message translates to:
  /// **'يُفتح في المتصفح'**
  String get webOpen;

  /// No description provided for @flowsFailed14.
  ///
  /// In ar, this message translates to:
  /// **'فشلت في 14 يوماً'**
  String get flowsFailed14;

  /// No description provided for @securityScoreShort.
  ///
  /// In ar, this message translates to:
  /// **'من 100'**
  String get securityScoreShort;

  /// No description provided for @securityBad.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج إصلاحاً'**
  String get securityBad;

  /// No description provided for @securityWarn.
  ///
  /// In ar, this message translates to:
  /// **'للمتابعة'**
  String get securityWarn;

  /// No description provided for @securityOk.
  ///
  /// In ar, this message translates to:
  /// **'سليمة'**
  String get securityOk;

  /// No description provided for @agendaCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} موعد'**
  String agendaCount(int n);

  /// No description provided for @filesSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ الملف'**
  String get filesSaved;

  /// No description provided for @messageYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get messageYou;

  /// No description provided for @inventoryProgress.
  ///
  /// In ar, this message translates to:
  /// **'عُثر على {n} من {m}'**
  String inventoryProgress(int n, int m);

  /// No description provided for @inventoryLive.
  ///
  /// In ar, this message translates to:
  /// **'جلسة مفتوحة'**
  String get inventoryLive;

  /// No description provided for @inventoryItems.
  ///
  /// In ar, this message translates to:
  /// **'أصول الجلسة'**
  String get inventoryItems;

  /// No description provided for @inventoryScans.
  ///
  /// In ar, this message translates to:
  /// **'آخر المسحات'**
  String get inventoryScans;

  /// No description provided for @inventoryEnterCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز يدوياً'**
  String get inventoryEnterCode;

  /// No description provided for @inventoryClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get inventoryClosed;

  /// No description provided for @inventoryDone.
  ///
  /// In ar, this message translates to:
  /// **'طُوبقت الجلسة'**
  String get inventoryDone;

  /// No description provided for @askIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'إجابة جزئية: بعض المصادر لم يكتمل'**
  String get askIncomplete;

  /// No description provided for @askRows.
  ///
  /// In ar, this message translates to:
  /// **'{n} سجل'**
  String askRows(int n);

  /// No description provided for @askHidden.
  ///
  /// In ar, this message translates to:
  /// **'أُخفيت هذه الإجابة لتغير صلاحياتك'**
  String get askHidden;

  /// No description provided for @savedOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح في مكانها'**
  String get savedOpen;

  /// No description provided for @channelsRooms.
  ///
  /// In ar, this message translates to:
  /// **'الغرف'**
  String get channelsRooms;

  /// No description provided for @channelsGroups.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات'**
  String get channelsGroups;

  /// No description provided for @channelsUnfavorite.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التثبيت'**
  String get channelsUnfavorite;

  /// No description provided for @agendaPrevMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get agendaPrevMonth;

  /// No description provided for @agendaNextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر التالي'**
  String get agendaNextMonth;

  /// No description provided for @agendaOverflow.
  ///
  /// In ar, this message translates to:
  /// **'في هذا الشهر أكثر مما يُعرض هنا؛ ضيّق المدى من الويب'**
  String get agendaOverflow;

  /// No description provided for @reportsTotal.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل'**
  String get reportsTotal;

  /// No description provided for @reportsPendingState.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المراجعة'**
  String get reportsPendingState;

  /// No description provided for @reportsAcceptedState.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get reportsAcceptedState;

  /// No description provided for @reportsReviseState.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج تعديلاً'**
  String get reportsReviseState;

  /// No description provided for @portalOpenTickets.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get portalOpenTickets;

  /// No description provided for @scannerTorch.
  ///
  /// In ar, this message translates to:
  /// **'المصباح'**
  String get scannerTorch;

  /// No description provided for @listAsFace.
  ///
  /// In ar, this message translates to:
  /// **'بهيئتها'**
  String get listAsFace;

  /// No description provided for @listAsRows.
  ///
  /// In ar, this message translates to:
  /// **'سطور'**
  String get listAsRows;

  /// No description provided for @listEnd.
  ///
  /// In ar, this message translates to:
  /// **'هذا كل شيء'**
  String get listEnd;

  /// No description provided for @faceWhen.
  ///
  /// In ar, this message translates to:
  /// **'إذا'**
  String get faceWhen;

  /// No description provided for @faceThen.
  ///
  /// In ar, this message translates to:
  /// **'فإن'**
  String get faceThen;

  /// No description provided for @faceTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get faceTo;

  /// No description provided for @faceLow.
  ///
  /// In ar, this message translates to:
  /// **'بلغ حد إعادة الطلب'**
  String get faceLow;

  /// No description provided for @faceNoDate.
  ///
  /// In ar, this message translates to:
  /// **'بلا تاريخ'**
  String get faceNoDate;

  /// No description provided for @faceOf.
  ///
  /// In ar, this message translates to:
  /// **'من {total}'**
  String faceOf(String total);

  /// No description provided for @recordAbout.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get recordAbout;

  /// No description provided for @recordLinks.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط بـ'**
  String get recordLinks;

  /// No description provided for @filesOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح الملف'**
  String get filesOpen;

  /// No description provided for @commentsWriteFirst.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ النقاش على هذا السجل'**
  String get commentsWriteFirst;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// No description provided for @leaveDecide.
  ///
  /// In ar, this message translates to:
  /// **'قرار الإجازة'**
  String get leaveDecide;

  /// No description provided for @leaveNoTurn.
  ///
  /// In ar, this message translates to:
  /// **'القرار ليس لك في هذه الإجازة'**
  String get leaveNoTurn;

  /// No description provided for @quoteSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل العرض'**
  String get quoteSent;

  /// No description provided for @quoteEscalated.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز حد الإرسال فأُحيل للاعتماد'**
  String get quoteEscalated;

  /// No description provided for @quoteAccepted.
  ///
  /// In ar, this message translates to:
  /// **'سُجل قبول العرض'**
  String get quoteAccepted;

  /// No description provided for @purchaseReceived.
  ///
  /// In ar, this message translates to:
  /// **'سُجل الاستلام'**
  String get purchaseReceived;

  /// No description provided for @custodyHeld.
  ///
  /// In ar, this message translates to:
  /// **'العهدة لدى {name}'**
  String custodyHeld(String name);

  /// No description provided for @formNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا تغييرات للحفظ'**
  String get formNothing;

  /// No description provided for @formSecretKeep.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً لإبقاء القيمة الحالية'**
  String get formSecretKeep;

  /// No description provided for @formFix.
  ///
  /// In ar, this message translates to:
  /// **'راجع {n} حقول قبل الحفظ'**
  String formFix(int n);

  /// No description provided for @fieldTagsHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الوسم ثم اضغط إدخال'**
  String get fieldTagsHint;

  /// No description provided for @fieldPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get fieldPick;

  /// No description provided for @fieldClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح القيمة'**
  String get fieldClear;

  /// No description provided for @approvalStampOk.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get approvalStampOk;

  /// No description provided for @approvalStampNo.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get approvalStampNo;

  /// No description provided for @approvalReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get approvalReason;

  /// No description provided for @approvalDue.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب قبل'**
  String get approvalDue;

  /// No description provided for @approvalNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة القرار (اختياري)'**
  String get approvalNote;

  /// No description provided for @approvalEditOp.
  ///
  /// In ar, this message translates to:
  /// **'يعدّل السجل عند الاعتماد'**
  String get approvalEditOp;

  /// No description provided for @approvalDeleteOp.
  ///
  /// In ar, this message translates to:
  /// **'يحذف السجل عند الاعتماد'**
  String get approvalDeleteOp;

  /// No description provided for @approvalAbout.
  ///
  /// In ar, this message translates to:
  /// **'طلب {type}'**
  String approvalAbout(String type);

  /// No description provided for @notifNeedsYou.
  ///
  /// In ar, this message translates to:
  /// **'تنتظر فعلاً منك'**
  String get notifNeedsYou;

  /// No description provided for @notifNew.
  ///
  /// In ar, this message translates to:
  /// **'غير مقروءة'**
  String get notifNew;

  /// No description provided for @notifEarlier.
  ///
  /// In ar, this message translates to:
  /// **'سبقت'**
  String get notifEarlier;

  /// No description provided for @notifAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get notifAll;

  /// No description provided for @notifUnread.
  ///
  /// In ar, this message translates to:
  /// **'غير المقروء ({n})'**
  String notifUnread(int n);

  /// No description provided for @notifMute.
  ///
  /// In ar, this message translates to:
  /// **'كتم هذا النوع'**
  String get notifMute;

  /// No description provided for @notifMuted.
  ///
  /// In ar, this message translates to:
  /// **'كُتم: {name}'**
  String notifMuted(String name);

  /// No description provided for @notifMarkRead.
  ///
  /// In ar, this message translates to:
  /// **'تعليم مقروءاً'**
  String get notifMarkRead;

  /// No description provided for @notifPrefs.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي يصلك'**
  String get notifPrefs;

  /// No description provided for @notifPrefsHint.
  ///
  /// In ar, this message translates to:
  /// **'المكتوم لا يصل، ويبقى السجل في مكانه.'**
  String get notifPrefsHint;

  /// No description provided for @notifNoTarget.
  ///
  /// In ar, this message translates to:
  /// **'إشعار للعلم، لا سجل يُفتح له'**
  String get notifNoTarget;

  /// No description provided for @notifClear.
  ///
  /// In ar, this message translates to:
  /// **'لا جديد'**
  String get notifClear;

  /// No description provided for @workNow.
  ///
  /// In ar, this message translates to:
  /// **'الأقرب'**
  String get workNow;

  /// No description provided for @accountAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر واللغة'**
  String get accountAppearance;

  /// No description provided for @accountTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات'**
  String get accountTools;

  /// No description provided for @accountLeave.
  ///
  /// In ar, this message translates to:
  /// **'الخروج'**
  String get accountLeave;

  /// No description provided for @accountRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get accountRole;

  /// No description provided for @sessionsThis.
  ///
  /// In ar, this message translates to:
  /// **'هذا الجهاز'**
  String get sessionsThis;

  /// No description provided for @sessionsActiveNote.
  ///
  /// In ar, this message translates to:
  /// **'آخر استخدام {when}'**
  String sessionsActiveNote(String when);

  /// No description provided for @sessionsEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get sessionsEnd;

  /// No description provided for @sessionsEndBody.
  ///
  /// In ar, this message translates to:
  /// **'يخرج هذا الجهاز من الحساب فوراً.'**
  String get sessionsEndBody;

  /// No description provided for @sessionsUnknown.
  ///
  /// In ar, this message translates to:
  /// **'جهاز غير معرّف'**
  String get sessionsUnknown;

  /// No description provided for @membersActive.
  ///
  /// In ar, this message translates to:
  /// **'لهم وصول'**
  String get membersActive;

  /// No description provided for @membersInvited.
  ///
  /// In ar, this message translates to:
  /// **'دعوات لم تُفعّل'**
  String get membersInvited;

  /// No description provided for @membersSuspended.
  ///
  /// In ar, this message translates to:
  /// **'وصولهم مسحوب'**
  String get membersSuspended;

  /// No description provided for @membersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أعضاء لهذا العميل بعد'**
  String get membersEmpty;

  /// No description provided for @trackingIntro.
  ///
  /// In ar, this message translates to:
  /// **'موقعك يُشارك أثناء الجلسة فقط'**
  String get trackingIntro;

  /// No description provided for @trackingIntroBody.
  ///
  /// In ar, this message translates to:
  /// **'تبدأها أنت وتنهيها أنت، والمؤشر ظاهر ما دامت تعمل.'**
  String get trackingIntroBody;

  /// No description provided for @trackingPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الإرسال'**
  String get trackingPending;

  /// No description provided for @trackingSentLabel.
  ///
  /// In ar, this message translates to:
  /// **'نقاط أُرسلت'**
  String get trackingSentLabel;

  /// No description provided for @trackingSince.
  ///
  /// In ar, this message translates to:
  /// **'بدأت {time}'**
  String trackingSince(String time);

  /// No description provided for @activationStepCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get activationStepCode;

  /// No description provided for @activationStepPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get activationStepPassword;

  /// No description provided for @activationStepDone.
  ///
  /// In ar, this message translates to:
  /// **'الدخول'**
  String get activationStepDone;

  /// No description provided for @portalDelivery.
  ///
  /// In ar, this message translates to:
  /// **'تسليم المشاريع'**
  String get portalDelivery;

  /// No description provided for @portalDueInvoices.
  ///
  /// In ar, this message translates to:
  /// **'فواتير مستحقة'**
  String get portalDueInvoices;

  /// No description provided for @portalLaunch.
  ///
  /// In ar, this message translates to:
  /// **'الإطلاق {date}'**
  String portalLaunch(String date);

  /// No description provided for @portalLaunched.
  ///
  /// In ar, this message translates to:
  /// **'أُطلق {date}'**
  String portalLaunched(String date);

  /// No description provided for @portalUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get portalUnpaid;

  /// No description provided for @portalPaidAll.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة بالكامل'**
  String get portalPaidAll;

  /// No description provided for @portalInvoiceDue.
  ///
  /// In ar, this message translates to:
  /// **'تستحق {date}'**
  String portalInvoiceDue(String date);

  /// No description provided for @portalInvoicesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا فواتير بعد'**
  String get portalInvoicesEmpty;

  /// No description provided for @portalProjectsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مشاريع بعد'**
  String get portalProjectsEmpty;

  /// No description provided for @portalDocsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُشارك معك وثائق بعد'**
  String get portalDocsEmpty;

  /// No description provided for @portalChatsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا محادثات بعد'**
  String get portalChatsEmpty;

  /// No description provided for @portalValid.
  ///
  /// In ar, this message translates to:
  /// **'سارية حتى {date}'**
  String portalValid(String date);

  /// No description provided for @portalExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت {date}'**
  String portalExpired(String date);

  /// No description provided for @ticketsOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get ticketsOpen;

  /// No description provided for @ticketsClosed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلقت'**
  String get ticketsClosed;

  /// No description provided for @ticketsProject.
  ///
  /// In ar, this message translates to:
  /// **'المشروع'**
  String get ticketsProject;

  /// No description provided for @ticketsNoProject.
  ///
  /// In ar, this message translates to:
  /// **'بلا مشروع'**
  String get ticketsNoProject;

  /// No description provided for @ticketsClient.
  ///
  /// In ar, this message translates to:
  /// **'الجهة'**
  String get ticketsClient;

  /// No description provided for @ticketsOpenExisting.
  ///
  /// In ar, this message translates to:
  /// **'فتح الطلب القائم'**
  String get ticketsOpenExisting;

  /// No description provided for @searchOpenIn.
  ///
  /// In ar, this message translates to:
  /// **'في {name}'**
  String searchOpenIn(String name);

  /// No description provided for @searchGo.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى'**
  String get searchGo;

  /// No description provided for @searchCreate.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ'**
  String get searchCreate;

  /// No description provided for @ticketsReplies.
  ///
  /// In ar, this message translates to:
  /// **'الردود'**
  String get ticketsReplies;

  /// No description provided for @dateEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت قبل {n} يوم'**
  String dateEnded(int n);

  /// No description provided for @askRead.
  ///
  /// In ar, this message translates to:
  /// **'قرأ {label}: {n} سجل'**
  String askRead(String label, int n);

  /// No description provided for @askYourData.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get askYourData;

  /// No description provided for @askWriting.
  ///
  /// In ar, this message translates to:
  /// **'يحلل ما قرأه…'**
  String get askWriting;

  /// No description provided for @channelsRole.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الدور'**
  String get channelsRole;

  /// No description provided for @channelsRoleOf.
  ///
  /// In ar, this message translates to:
  /// **'دور {name}'**
  String channelsRoleOf(String name);

  /// No description provided for @channelsRoleOwner.
  ///
  /// In ar, this message translates to:
  /// **'مالك'**
  String get channelsRoleOwner;

  /// No description provided for @channelsRoleModerator.
  ///
  /// In ar, this message translates to:
  /// **'مشرف'**
  String get channelsRoleModerator;

  /// No description provided for @channelsRoleMember.
  ///
  /// In ar, this message translates to:
  /// **'عضو'**
  String get channelsRoleMember;

  /// No description provided for @channelsRoleGuest.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get channelsRoleGuest;

  /// No description provided for @channelsRoleOwnerHint.
  ///
  /// In ar, this message translates to:
  /// **'يدير القناة وكل أعضائها'**
  String get channelsRoleOwnerHint;

  /// No description provided for @channelsRoleModeratorHint.
  ///
  /// In ar, this message translates to:
  /// **'يضيف الأعضاء والضيوف ويزيلهم'**
  String get channelsRoleModeratorHint;

  /// No description provided for @channelsRoleMemberHint.
  ///
  /// In ar, this message translates to:
  /// **'يقرأ ويكتب'**
  String get channelsRoleMemberHint;

  /// No description provided for @channelsRoleGuestHint.
  ///
  /// In ar, this message translates to:
  /// **'يقرأ ولا يكتب'**
  String get channelsRoleGuestHint;

  /// No description provided for @channelsRoleOwnerGrant.
  ///
  /// In ar, this message translates to:
  /// **'سيدير القناة وأعضاءها مثلك، ويمكنه تغيير دورك.'**
  String get channelsRoleOwnerGrant;

  /// No description provided for @channelsRoleOwnerDrop.
  ///
  /// In ar, this message translates to:
  /// **'لن يملك إدارة القناة بعد هذا التغيير.'**
  String get channelsRoleOwnerDrop;

  /// No description provided for @notificationChannelName.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات لينوميا هب'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل والاعتمادات والتنبيهات من مساحة عملك'**
  String get notificationChannelDescription;

  /// No description provided for @pushPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة — فعّل إذن الإشعارات من إعدادات الجهاز'**
  String get pushPermissionDenied;

  /// No description provided for @pushAwaitingToken.
  ///
  /// In ar, this message translates to:
  /// **'مهيأة — بانتظار رمز الجهاز'**
  String get pushAwaitingToken;

  /// No description provided for @pushBannerDefaultTitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعار جديد'**
  String get pushBannerDefaultTitle;

  /// No description provided for @pushBannerOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get pushBannerOpen;

  /// No description provided for @pushTestReceived.
  ///
  /// In ar, this message translates to:
  /// **'وصل إشعار تجريبي من مركز منصة الجوال'**
  String get pushTestReceived;

  /// No description provided for @notificationNoTarget.
  ///
  /// In ar, this message translates to:
  /// **'لا وجهة لهذا الإشعار'**
  String get notificationNoTarget;

  /// No description provided for @appVersionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get appVersionTitle;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'إصدار أحدث متاح'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In ar, this message translates to:
  /// **'التحديث اختياري الآن — افتح المتجر'**
  String get updateAvailableBody;

  /// No description provided for @supportTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get supportTitle;

  /// No description provided for @pinsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المثبتات'**
  String get pinsTitle;

  /// No description provided for @pinsHint.
  ///
  /// In ar, this message translates to:
  /// **'ما تثبته هنا يظهر في الرئيسية على الجوال وفي شريطك على الويب.'**
  String get pinsHint;

  /// No description provided for @pinsCount.
  ///
  /// In ar, this message translates to:
  /// **'مثبت {count} من {max}'**
  String pinsCount(int count, int max);

  /// No description provided for @pinsFilter.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الوجهات'**
  String get pinsFilter;

  /// No description provided for @pinsEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get pinsEdit;

  /// No description provided for @accountAbout.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get accountAbout;

  /// No description provided for @stateOfflineSyncedAt.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة {when}'**
  String stateOfflineSyncedAt(String when);

  /// No description provided for @trackingUnsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'نقاط لم تُرسل: {count}'**
  String trackingUnsentTitle(int count);

  /// No description provided for @trackingUnsentBody.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الوصول إلى الخادم. الجمع متوقف، والنقاط باقية ما دام التطبيق مفتوحاً: أعد الإنهاء عند عودة الاتصال، أو أنهِ الآن دونها.'**
  String get trackingUnsentBody;

  /// No description provided for @trackingEndWithout.
  ///
  /// In ar, this message translates to:
  /// **'الإنهاء دون إرسالها'**
  String get trackingEndWithout;

  /// No description provided for @trackingKeep.
  ///
  /// In ar, this message translates to:
  /// **'الاحتفاظ بها'**
  String get trackingKeep;

  /// No description provided for @trackingEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة التتبع'**
  String get trackingEnded;

  /// No description provided for @trackingStopped.
  ///
  /// In ar, this message translates to:
  /// **'توقف الجمع، والجلسة لم تُغلق بعد'**
  String get trackingStopped;

  /// No description provided for @trackingClosed.
  ///
  /// In ar, this message translates to:
  /// **'أغلق الخادم الجلسة. ابدأ جلسة جديدة للمتابعة.'**
  String get trackingClosed;

  /// No description provided for @trackingNoSignal.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة الموقع. تحقق من خدمة الموقع في الجهاز.'**
  String get trackingNoSignal;

  /// No description provided for @workdayCheckedNoLocation.
  ///
  /// In ar, this message translates to:
  /// **'سُجل بلا موقع: تعذرت قراءته'**
  String get workdayCheckedNoLocation;

  /// No description provided for @attendanceAlreadyIn.
  ///
  /// In ar, this message translates to:
  /// **'سُجل حضورك اليوم مسبقاً'**
  String get attendanceAlreadyIn;

  /// No description provided for @attendanceOpenShift.
  ///
  /// In ar, this message translates to:
  /// **'لديك وردية مفتوحة من يوم سابق. سجل انصرافك منها أولاً.'**
  String get attendanceOpenShift;

  /// No description provided for @attendanceNotIn.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجل حضوراً بعد'**
  String get attendanceNotIn;

  /// No description provided for @attendanceAlreadyOut.
  ///
  /// In ar, this message translates to:
  /// **'سُجل انصرافك مسبقاً'**
  String get attendanceAlreadyOut;

  /// No description provided for @attendanceConsentRequired.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الموقع يتطلب موافقتك الصريحة'**
  String get attendanceConsentRequired;

  /// No description provided for @groupAddPeople.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مشاركين'**
  String get groupAddPeople;

  /// No description provided for @groupForkExplain.
  ///
  /// In ar, this message translates to:
  /// **'تُنشأ مجموعة جديدة بالأعضاء الحاليين والجدد بلا سجل سابق، وتبقى هذه المجموعة كما هي.'**
  String get groupForkExplain;

  /// No description provided for @groupForkAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء المجموعة'**
  String get groupForkAction;

  /// No description provided for @groupForked.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت المجموعة الجديدة'**
  String get groupForked;

  /// No description provided for @whyLeaveDecided.
  ///
  /// In ar, this message translates to:
  /// **'حُسم هذا الطلب'**
  String get whyLeaveDecided;

  /// No description provided for @whyLeaveSelf.
  ///
  /// In ar, this message translates to:
  /// **'طلبك أنت: يقرره مديرك أو الموارد البشرية'**
  String get whyLeaveSelf;

  /// No description provided for @whyLeaveNotDecider.
  ///
  /// In ar, this message translates to:
  /// **'يقرر هذا الطلب مدير الموظف أو الموارد البشرية'**
  String get whyLeaveNotDecider;

  /// No description provided for @whyPaySettled.
  ///
  /// In ar, this message translates to:
  /// **'سُدد المبلغ كاملاً'**
  String get whyPaySettled;

  /// No description provided for @whyPayDead.
  ///
  /// In ar, this message translates to:
  /// **'لا تُسجل دفعة على مستند ملغى أو مسودة'**
  String get whyPayDead;

  /// No description provided for @whyCustodyNotHeld.
  ///
  /// In ar, this message translates to:
  /// **'ليس في عهدة أحد الآن'**
  String get whyCustodyNotHeld;

  /// No description provided for @salesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات الشركة'**
  String get salesTitle;

  /// No description provided for @salesAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي تغيّر ومن أين'**
  String get salesAbout;

  /// No description provided for @salesUp.
  ///
  /// In ar, this message translates to:
  /// **'{name} زادت'**
  String salesUp(String name);

  /// No description provided for @salesDown.
  ///
  /// In ar, this message translates to:
  /// **'{name} نقصت'**
  String salesDown(String name);

  /// No description provided for @salesFlat.
  ///
  /// In ar, this message translates to:
  /// **'{name} كما كانت'**
  String salesFlat(String name);

  /// No description provided for @salesUnknown.
  ///
  /// In ar, this message translates to:
  /// **'{name}: المقارنة غير متاحة'**
  String salesUnknown(String name);

  /// No description provided for @salesNow.
  ///
  /// In ar, this message translates to:
  /// **'هذه الفترة'**
  String get salesNow;

  /// No description provided for @salesBefore.
  ///
  /// In ar, this message translates to:
  /// **'فترة المقارنة'**
  String get salesBefore;

  /// No description provided for @salesFromTo.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String salesFromTo(String from, String to);

  /// No description provided for @salesWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي صنع الفرق'**
  String get salesWhy;

  /// No description provided for @salesNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'لا تفصيل لهذه الفترة'**
  String get salesNoGroups;

  /// No description provided for @salesCompany.
  ///
  /// In ar, this message translates to:
  /// **'الشركة'**
  String get salesCompany;

  /// No description provided for @salesPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get salesPeriod;

  /// No description provided for @salesCompare.
  ///
  /// In ar, this message translates to:
  /// **'مقابل'**
  String get salesCompare;

  /// No description provided for @salesMetric.
  ///
  /// In ar, this message translates to:
  /// **'المؤشر'**
  String get salesMetric;

  /// No description provided for @salesSource.
  ///
  /// In ar, this message translates to:
  /// **'من أين هذا الرقم'**
  String get salesSource;

  /// No description provided for @salesThrough.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الاستيراد حتى {at}'**
  String salesThrough(String at);

  /// No description provided for @salesDocs.
  ///
  /// In ar, this message translates to:
  /// **'المستندات خلف الرقم'**
  String get salesDocs;

  /// No description provided for @salesDocsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مستندات في هذه الفترة'**
  String get salesDocsEmpty;

  /// No description provided for @salesDocsTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع من هذه المستندات'**
  String get salesDocsTotal;

  /// No description provided for @salesDocsNoRate.
  ///
  /// In ar, this message translates to:
  /// **'المجموع غير متاح: سعر صرف ناقص'**
  String get salesDocsNoRate;

  /// No description provided for @salesRefund.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get salesRefund;

  /// No description provided for @salesTaskOpen.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة جارية'**
  String get salesTaskOpen;

  /// No description provided for @salesTaskTaken.
  ///
  /// In ar, this message translates to:
  /// **'لهذه الشركة مهمة متابعة مفتوحة عند زميل لك'**
  String get salesTaskTaken;

  /// No description provided for @salesProposed.
  ///
  /// In ar, this message translates to:
  /// **'مهمة مقترحة تنتظر قرارك'**
  String get salesProposed;

  /// No description provided for @salesProposedNote.
  ///
  /// In ar, this message translates to:
  /// **'عن الفترة من {from} إلى {to}. لا تُنشأ حتى تعتمدها.'**
  String salesProposedNote(String from, String to);

  /// No description provided for @salesOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'تابِع هذا الانخفاض بمهمة'**
  String get salesOwnTask;

  /// No description provided for @salesReview.
  ///
  /// In ar, this message translates to:
  /// **'راجعها واعتمدها'**
  String get salesReview;

  /// No description provided for @salesCreateTask.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ المهمة'**
  String get salesCreateTask;

  /// No description provided for @salesReject.
  ///
  /// In ar, this message translates to:
  /// **'ارفض الاقتراح'**
  String get salesReject;

  /// No description provided for @salesRejectWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get salesRejectWhy;

  /// No description provided for @salesRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الاقتراح، ولن يعود لهذا الانخفاض نفسه'**
  String get salesRejected;

  /// No description provided for @salesTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المهمة'**
  String get salesTaskTitle;

  /// No description provided for @salesTaskWho.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول'**
  String get salesTaskWho;

  /// No description provided for @salesTaskNobody.
  ///
  /// In ar, this message translates to:
  /// **'بلا مسؤول بعد'**
  String get salesTaskNobody;

  /// No description provided for @salesTaskDue.
  ///
  /// In ar, this message translates to:
  /// **'الموعد: {date}'**
  String salesTaskDue(String date);

  /// No description provided for @salesTaskCreated.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت مهمة المتابعة'**
  String get salesTaskCreated;

  /// No description provided for @salesTaskExists.
  ///
  /// In ar, this message translates to:
  /// **'لهذا الانخفاض مهمة مفتوحة، وهذه هي'**
  String get salesTaskExists;

  /// No description provided for @salesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أرقام مبيعات لحسابك'**
  String get salesNone;

  /// No description provided for @askFollowUp.
  ///
  /// In ar, this message translates to:
  /// **'راجع الأرقام وتابعها بمهمة'**
  String get askFollowUp;

  /// No description provided for @askOpenFigures.
  ///
  /// In ar, this message translates to:
  /// **'افتح الأرقام ومستنداتها'**
  String get askOpenFigures;

  /// No description provided for @daysN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 يوم} one{يوم واحد} two{يومان} few{{n} أيام} many{{n} يوماً} other{{n} يوم}}'**
  String daysN(int n);

  /// No description provided for @figuresSource.
  ///
  /// In ar, this message translates to:
  /// **'من أين هذه الأرقام'**
  String get figuresSource;

  /// No description provided for @figuresNotThrough.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرف متى اكتمل آخر استيراد'**
  String get figuresNotThrough;

  /// No description provided for @figuresAsOf.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم مكتمل: {day}'**
  String figuresAsOf(String day);

  /// No description provided for @figuresOneTask.
  ///
  /// In ar, this message translates to:
  /// **'تُنشأ مهمة واحدة لهذه الشركة، ورابطها يعود إلى هذه الأرقام.'**
  String get figuresOneTask;

  /// No description provided for @figuresLastTask.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة السابقة'**
  String get figuresLastTask;

  /// No description provided for @figuresTaskExists.
  ///
  /// In ar, this message translates to:
  /// **'لهذه الشركة مهمة متابعة مفتوحة، وهذه هي'**
  String get figuresTaskExists;

  /// No description provided for @booksHidden.
  ///
  /// In ar, this message translates to:
  /// **'{name}: محجوب عنك'**
  String booksHidden(String name);

  /// No description provided for @booksOverdueGross.
  ///
  /// In ar, this message translates to:
  /// **'المتأخر {v} قبل خصم ما لم يُطابق'**
  String booksOverdueGross(String v);

  /// No description provided for @stockNoUnit.
  ///
  /// In ar, this message translates to:
  /// **'وحدة هذا الصنف لم يذكرها المصدر.'**
  String get stockNoUnit;

  /// No description provided for @customersSubscribed.
  ///
  /// In ar, this message translates to:
  /// **'ومن طال صمته وله اشتراك جارٍ في أودو لا يُعد متوقفاً: {n}.'**
  String customersSubscribed(int n);

  /// No description provided for @booksTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفاتر الشركة'**
  String get booksTitle;

  /// No description provided for @booksAbout.
  ///
  /// In ar, this message translates to:
  /// **'الربح، وما لنا وما علينا، والنقد'**
  String get booksAbout;

  /// No description provided for @booksProfit.
  ///
  /// In ar, this message translates to:
  /// **'الربح في الدفاتر'**
  String get booksProfit;

  /// No description provided for @booksLoss.
  ///
  /// In ar, this message translates to:
  /// **'خسارة في الدفاتر'**
  String get booksLoss;

  /// No description provided for @booksUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'{name}: غير متاح'**
  String booksUnavailable(String name);

  /// No description provided for @booksNoCompare.
  ///
  /// In ar, this message translates to:
  /// **'بلا مقارنة: {why}'**
  String booksNoCompare(String why);

  /// No description provided for @booksAgainst.
  ///
  /// In ar, this message translates to:
  /// **'مقابل {from} إلى {to}'**
  String booksAgainst(String from, String to);

  /// No description provided for @booksWas.
  ///
  /// In ar, this message translates to:
  /// **'كان {v}'**
  String booksWas(String v);

  /// No description provided for @booksIncome.
  ///
  /// In ar, this message translates to:
  /// **'إيراد الدفاتر'**
  String get booksIncome;

  /// No description provided for @booksCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة المبيعات'**
  String get booksCost;

  /// No description provided for @booksExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get booksExpenses;

  /// No description provided for @booksNet.
  ///
  /// In ar, this message translates to:
  /// **'الربح'**
  String get booksNet;

  /// No description provided for @booksNetLoss.
  ///
  /// In ar, this message translates to:
  /// **'الخسارة'**
  String get booksNetLoss;

  /// No description provided for @booksNoGross.
  ///
  /// In ar, this message translates to:
  /// **'لا تكلفة مبيعات مرحّلة في هذه الفترة، فلا يُحسب ربح إجمالي.'**
  String get booksNoGross;

  /// No description provided for @booksUs.
  ///
  /// In ar, this message translates to:
  /// **'لنا'**
  String get booksUs;

  /// No description provided for @booksThem.
  ///
  /// In ar, this message translates to:
  /// **'علينا'**
  String get booksThem;

  /// No description provided for @booksReceivable.
  ///
  /// In ar, this message translates to:
  /// **'المستحق لنا'**
  String get booksReceivable;

  /// No description provided for @booksPayable.
  ///
  /// In ar, this message translates to:
  /// **'المستحق علينا'**
  String get booksPayable;

  /// No description provided for @booksDayEnd.
  ///
  /// In ar, this message translates to:
  /// **'في نهاية {day}'**
  String booksDayEnd(String day);

  /// No description provided for @booksOverdue.
  ///
  /// In ar, this message translates to:
  /// **'المتأخر {v}'**
  String booksOverdue(String v);

  /// No description provided for @booksUnapplied.
  ///
  /// In ar, this message translates to:
  /// **'منها {v} دفعات وإشعارات لم تُطابق بفواتيرها بعد.'**
  String booksUnapplied(String v);

  /// No description provided for @booksLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر منذ {days}'**
  String booksLate(String days);

  /// No description provided for @booksNotDue.
  ///
  /// In ar, this message translates to:
  /// **'لم يستحق بعد'**
  String get booksNotDue;

  /// No description provided for @booksCredit.
  ///
  /// In ar, this message translates to:
  /// **'دفعات لم تُطابق بعد'**
  String get booksCredit;

  /// No description provided for @booksAllParties.
  ///
  /// In ar, this message translates to:
  /// **'كل الأطراف ({n})'**
  String booksAllParties(int n);

  /// No description provided for @booksOpenDocs.
  ///
  /// In ar, this message translates to:
  /// **'افتح المستندات ({n})'**
  String booksOpenDocs(int n);

  /// No description provided for @booksNamesHidden.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الأطراف لا تظهر لحسابك.'**
  String get booksNamesHidden;

  /// No description provided for @booksNothingUs.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء مستحق لنا في ذلك اليوم.'**
  String get booksNothingUs;

  /// No description provided for @booksNothingThem.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء مستحق علينا في ذلك اليوم.'**
  String get booksNothingThem;

  /// No description provided for @booksNothingHere.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء مفتوح بهذا الشرط في ذلك اليوم.'**
  String get booksNothingHere;

  /// No description provided for @booksCash.
  ///
  /// In ar, this message translates to:
  /// **'النقد في الدفتر'**
  String get booksCash;

  /// No description provided for @booksReceipts.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل من العملاء'**
  String get booksReceipts;

  /// No description provided for @booksStatements.
  ///
  /// In ar, this message translates to:
  /// **'القوائم'**
  String get booksStatements;

  /// No description provided for @booksStProfit.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الدخل'**
  String get booksStProfit;

  /// No description provided for @booksStBalance.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية العمومية'**
  String get booksStBalance;

  /// No description provided for @booksStTrial.
  ///
  /// In ar, this message translates to:
  /// **'ميزان المراجعة'**
  String get booksStTrial;

  /// No description provided for @booksStCash.
  ///
  /// In ar, this message translates to:
  /// **'حركة النقد'**
  String get booksStCash;

  /// No description provided for @booksIn.
  ///
  /// In ar, this message translates to:
  /// **'المبالغ بـ{cur}'**
  String booksIn(String cur);

  /// No description provided for @booksTrialEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حساب عليه رصيد أو حركة حتى هذا اليوم.'**
  String get booksTrialEmpty;

  /// No description provided for @booksLines.
  ///
  /// In ar, this message translates to:
  /// **'سطور الدفتر'**
  String get booksLines;

  /// No description provided for @booksLinesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا سطور مرحّلة بهذه الشروط.'**
  String get booksLinesEmpty;

  /// No description provided for @booksFromStart.
  ///
  /// In ar, this message translates to:
  /// **'من أول قيد حتى {to}'**
  String booksFromStart(String to);

  /// No description provided for @booksCashSides.
  ///
  /// In ar, this message translates to:
  /// **'الأطراف المقابلة لقيود النقد'**
  String get booksCashSides;

  /// No description provided for @booksDebit.
  ///
  /// In ar, this message translates to:
  /// **'مدين'**
  String get booksDebit;

  /// No description provided for @booksCredit2.
  ///
  /// In ar, this message translates to:
  /// **'دائن'**
  String get booksCredit2;

  /// No description provided for @booksDebitLessCredit.
  ///
  /// In ar, this message translates to:
  /// **'مدين ناقص دائن'**
  String get booksDebitLessCredit;

  /// No description provided for @booksShown.
  ///
  /// In ar, this message translates to:
  /// **'المعروض: {what}'**
  String booksShown(String what);

  /// No description provided for @booksShowAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get booksShowAll;

  /// No description provided for @booksParties.
  ///
  /// In ar, this message translates to:
  /// **'الأطراف'**
  String get booksParties;

  /// No description provided for @booksDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المستندات'**
  String get booksDocuments;

  /// No description provided for @booksAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get booksAll;

  /// No description provided for @booksDue.
  ///
  /// In ar, this message translates to:
  /// **'الاستحقاق {day}'**
  String booksDue(String day);

  /// No description provided for @booksOf.
  ///
  /// In ar, this message translates to:
  /// **'من أصل {v}'**
  String booksOf(String v);

  /// No description provided for @booksNegative.
  ///
  /// In ar, this message translates to:
  /// **'السالب دفعة أو إشعار لم يُطابق بفاتورته بعد.'**
  String get booksNegative;

  /// No description provided for @booksReceiptsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا دفعة من عميل في هذه الفترة. هذا صفر مقروء من المصدر.'**
  String get booksReceiptsEmpty;

  /// No description provided for @booksUnclear.
  ///
  /// In ar, this message translates to:
  /// **'قد تكون تحويلاً داخلياً'**
  String get booksUnclear;

  /// No description provided for @booksSourceNote.
  ///
  /// In ar, this message translates to:
  /// **'القيود المرحّلة كما استُوردت من أودو للقراءة. لا يدخل فيها قيد مسجل في Hub.'**
  String get booksSourceNote;

  /// No description provided for @stockTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا سينفد ومتى'**
  String get stockTitle;

  /// No description provided for @stockAbout.
  ///
  /// In ar, this message translates to:
  /// **'من مخزون أودو وأوامر بيعه وشرائه'**
  String get stockAbout;

  /// No description provided for @stockNeeds.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا صنف يحتاج قراراً الآن} one{صنف واحد يحتاج قراراً} two{صنفان يحتاجان قراراً} few{{n} أصناف تحتاج قراراً} many{{n} صنفاً يحتاج قراراً} other{{n} صنف يحتاج قراراً}}'**
  String stockNeeds(int n);

  /// No description provided for @stockQtyUnknown.
  ///
  /// In ar, this message translates to:
  /// **'الكميات غير معلومة'**
  String get stockQtyUnknown;

  /// No description provided for @stockRateUnknown.
  ///
  /// In ar, this message translates to:
  /// **'معدل البيع غير معلوم: {why}. المعروض الكميات وحدها.'**
  String stockRateUnknown(String why);

  /// No description provided for @stockOrdersUnknown.
  ///
  /// In ar, this message translates to:
  /// **'ما طُلب من الموردين غير معلوم: {why}. فلا تُقترح كمية، ولا يُحكم على صنف قد يكون توريده في الطريق.'**
  String stockOrdersUnknown(String why);

  /// No description provided for @stockNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أصناف مخزنية في المصدر لهذه الشركة.'**
  String get stockNone;

  /// No description provided for @stockNoneState.
  ///
  /// In ar, this message translates to:
  /// **'لا صنف في هذه الحال.'**
  String get stockNoneState;

  /// No description provided for @stockNotJudged.
  ///
  /// In ar, this message translates to:
  /// **'غير معلومة ولم يُحكم عليها: {n}'**
  String stockNotJudged(int n);

  /// No description provided for @stockScale.
  ///
  /// In ar, this message translates to:
  /// **'الشريط أيام يكفيها المتاح، والعلامة مهلة طلب جديد، أو موعد التوريد القادم إن لم تُعلم. المقياس 60 يوماً.'**
  String get stockScale;

  /// No description provided for @stockFree.
  ///
  /// In ar, this message translates to:
  /// **'المتاح {v}'**
  String stockFree(String v);

  /// No description provided for @stockRate.
  ///
  /// In ar, this message translates to:
  /// **'يُباع {v} كل يوم'**
  String stockRate(String v);

  /// No description provided for @stockComing.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق {v}'**
  String stockComing(String v);

  /// No description provided for @stockComingOn.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق {v} تصل {day}'**
  String stockComingOn(String v, String day);

  /// No description provided for @stockComingLate.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق {v} فات موعدها'**
  String stockComingLate(String v);

  /// No description provided for @stockClass.
  ///
  /// In ar, this message translates to:
  /// **'{c, select, A{فئة أ} B{فئة ب} C{فئة ج} other{بلا مساهمة}}'**
  String stockClass(String c);

  /// No description provided for @stockOut.
  ///
  /// In ar, this message translates to:
  /// **'لا رصيد'**
  String get stockOut;

  /// No description provided for @stockNoSales.
  ///
  /// In ar, this message translates to:
  /// **'لا بيع في 90 يوماً'**
  String get stockNoSales;

  /// No description provided for @stockOrder.
  ///
  /// In ar, this message translates to:
  /// **'اطلب نحو {v}'**
  String stockOrder(String v);

  /// No description provided for @stockOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'تابِع ما ينفد بمهمة'**
  String get stockOwnTask;

  /// No description provided for @stockProposedNote.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها راصد المخزون من الأصناف التي تنفد قبل توريدها. لا تُنشأ حتى تعتمدها.'**
  String get stockProposedNote;

  /// No description provided for @stockRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الاقتراح، ولن يعود للأصناف نفسها'**
  String get stockRejected;

  /// No description provided for @stockHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف تُحسب'**
  String get stockHow;

  /// No description provided for @stockHowFree.
  ///
  /// In ar, this message translates to:
  /// **'المتاح: مجموع المواقع الداخلية ناقص المحجوز.'**
  String get stockHowFree;

  /// No description provided for @stockHowRate.
  ///
  /// In ar, this message translates to:
  /// **'البيع اليومي: كمية الأوامر المؤكدة في آخر 90 يوماً مكتملاً على أيامها. وأيام النفاد تُنزل المعدل عن الطلب الحقيقي.'**
  String get stockHowRate;

  /// No description provided for @stockHowLead.
  ///
  /// In ar, this message translates to:
  /// **'مهلة التوريد: من يوم الطلب إلى الموعد المخطط في ثلاثة أوامر وصلت كاملة، وإلا فمن الإعدادات: {v}.'**
  String stockHowLead(String v);

  /// No description provided for @stockLeadUnset.
  ///
  /// In ar, this message translates to:
  /// **'لم تُدخل'**
  String get stockLeadUnset;

  /// No description provided for @stockHowSuggest.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراح: ما يكفي المهلة واحتياطاً {safety} ومدة طلب {order}، ناقص المتاح وما في الطريق. وما في الطريق توريد إن وصل قبل النفاد وكفى حتى نهاية المهلة. ولا يُنشأ من هنا أمر شراء.'**
  String stockHowSuggest(String safety, String order);

  /// No description provided for @stockUnclassified.
  ///
  /// In ar, this message translates to:
  /// **'أصناف بيعت ولم يقل المصدر أهي مخزون، فهي خارج القائمة: {n}'**
  String stockUnclassified(int n);

  /// No description provided for @stockRunsOut.
  ///
  /// In ar, this message translates to:
  /// **'ينفد نحو {day}'**
  String stockRunsOut(String day);

  /// No description provided for @stockOutNow.
  ///
  /// In ar, this message translates to:
  /// **'لا رصيد متاحاً الآن'**
  String get stockOutNow;

  /// No description provided for @stockWhenUnknown.
  ///
  /// In ar, this message translates to:
  /// **'متى ينفد: غير معلوم'**
  String get stockWhenUnknown;

  /// No description provided for @stockLasts.
  ///
  /// In ar, this message translates to:
  /// **'يكفيها المتاح'**
  String get stockLasts;

  /// No description provided for @stockGap.
  ///
  /// In ar, this message translates to:
  /// **'{days} بلا رصيد قبل وصول التوريد'**
  String stockGap(String days);

  /// No description provided for @stockArrivesOn.
  ///
  /// In ar, this message translates to:
  /// **'يصل التوريد {day}'**
  String stockArrivesOn(String day);

  /// No description provided for @stockIfOrdered.
  ///
  /// In ar, this message translates to:
  /// **'لو طُلب اليوم وصل بعد {days}'**
  String stockIfOrdered(String days);

  /// No description provided for @stockSuggestWhy.
  ///
  /// In ar, this message translates to:
  /// **'تكفي مهلة التوريد {lead} واحتياطاً {safety} ومدة طلب {order}، بعد طرح المتاح وما في الطريق.'**
  String stockSuggestWhy(String lead, String safety, String order);

  /// No description provided for @stockNoSuggest.
  ///
  /// In ar, this message translates to:
  /// **'لا كمية مقترحة: {why}.'**
  String stockNoSuggest(String why);

  /// No description provided for @stockOnHand.
  ///
  /// In ar, this message translates to:
  /// **'في المواقع الداخلية'**
  String get stockOnHand;

  /// No description provided for @stockReserved.
  ///
  /// In ar, this message translates to:
  /// **'محجوز منها'**
  String get stockReserved;

  /// No description provided for @stockAvailable.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get stockAvailable;

  /// No description provided for @stockSold.
  ///
  /// In ar, this message translates to:
  /// **'بيع في {days}'**
  String stockSold(String days);

  /// No description provided for @stockDaily.
  ///
  /// In ar, this message translates to:
  /// **'البيع اليومي'**
  String get stockDaily;

  /// No description provided for @stockIncoming.
  ///
  /// In ar, this message translates to:
  /// **'طُلب ولم يصل'**
  String get stockIncoming;

  /// No description provided for @stockLead.
  ///
  /// In ar, this message translates to:
  /// **'مهلة التوريد المخططة'**
  String get stockLead;

  /// No description provided for @stockLeadItem.
  ///
  /// In ar, this message translates to:
  /// **'من أوامر شراء لهذا الصنف وصلت كاملة: {n}'**
  String stockLeadItem(int n);

  /// No description provided for @stockLeadVendor.
  ///
  /// In ar, this message translates to:
  /// **'من أوامر شراء من مورده الأخير وصلت كاملة: {n}'**
  String stockLeadVendor(int n);

  /// No description provided for @stockLeadSetting.
  ///
  /// In ar, this message translates to:
  /// **'من الإعدادات'**
  String get stockLeadSetting;

  /// No description provided for @stockUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معلوم'**
  String get stockUnknown;

  /// No description provided for @stockPurchases.
  ///
  /// In ar, this message translates to:
  /// **'أوامر الشراء التي لم تصل كاملة'**
  String get stockPurchases;

  /// No description provided for @stockPurchasesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أمر شراء مؤكداً ينتظر الوصول.'**
  String get stockPurchasesNone;

  /// No description provided for @stockDead.
  ///
  /// In ar, this message translates to:
  /// **'منها {v} فات موعدها بأكثر من 60 يوماً، فلا يُعوّل عليها في الحساب.'**
  String stockDead(String v);

  /// No description provided for @stockReceived.
  ///
  /// In ar, this message translates to:
  /// **'وصل {a} من {b}'**
  String stockReceived(String a, String b);

  /// No description provided for @stockPlanned.
  ///
  /// In ar, this message translates to:
  /// **'الموعد {day}'**
  String stockPlanned(String day);

  /// No description provided for @stockNoPlan.
  ///
  /// In ar, this message translates to:
  /// **'بلا موعد'**
  String get stockNoPlan;

  /// No description provided for @stockWhere.
  ///
  /// In ar, this message translates to:
  /// **'أين هو'**
  String get stockWhere;

  /// No description provided for @stockWhereNone.
  ///
  /// In ar, this message translates to:
  /// **'لا رصيد له في أي موقع. وهو صنف مخزني، فرصيده صفر.'**
  String get stockWhereNone;

  /// No description provided for @stockNoPlace.
  ///
  /// In ar, this message translates to:
  /// **'موقع بلا اسم'**
  String get stockNoPlace;

  /// No description provided for @stockHeld.
  ///
  /// In ar, this message translates to:
  /// **'محجوز {v}'**
  String stockHeld(String v);

  /// No description provided for @stockSalesDocs.
  ///
  /// In ar, this message translates to:
  /// **'أوامر البيع خلف هذا المعدل'**
  String get stockSalesDocs;

  /// No description provided for @customersTitle.
  ///
  /// In ar, this message translates to:
  /// **'عملاؤنا ومن نخسره'**
  String get customersTitle;

  /// No description provided for @customersAbout.
  ///
  /// In ar, this message translates to:
  /// **'الشرائح ومن توقف عن الشراء'**
  String get customersAbout;

  /// No description provided for @customersHidden.
  ///
  /// In ar, this message translates to:
  /// **'أسماء العملاء محجوبة عن حسابك، فتظهر هنا الأعداد والمجاميع وحدها.'**
  String get customersHidden;

  /// No description provided for @customersLapsed.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لم يتوقف أحد ممن يشترون بانتظام} one{عميل واحد توقف عن الشراء بعد انتظام} two{عميلان توقفا عن الشراء بعد انتظام} few{{n} عملاء توقفوا عن الشراء بعد انتظام} many{{n} عميلاً توقفوا عن الشراء بعد انتظام} other{{n} عميل توقفوا عن الشراء بعد انتظام}}'**
  String customersLapsed(int n);

  /// No description provided for @customersImportant.
  ///
  /// In ar, this message translates to:
  /// **'منهم {n} من الأكبر شراءً'**
  String customersImportant(int n);

  /// No description provided for @customersLapsedUnknown.
  ///
  /// In ar, this message translates to:
  /// **'من توقف عن الشراء: غير معلوم'**
  String get customersLapsedUnknown;

  /// No description provided for @customersRule.
  ///
  /// In ar, this message translates to:
  /// **'يُقاس كل عميل بإيقاعه: مضى على آخر أمر ثلاثة أضعاف فجوته المعتادة، وأسبوعان على الأقل، وأكثر من أطول انقطاع سابق له.'**
  String get customersRule;

  /// No description provided for @customersBase.
  ///
  /// In ar, this message translates to:
  /// **'يشترون بانتظام في آخر سنتين: {r}. وبلا إيقاع يُحكم به: {i}.'**
  String customersBase(int r, int i);

  /// No description provided for @customersEvery.
  ///
  /// In ar, this message translates to:
  /// **'وكان كل {days}'**
  String customersEvery(String days);

  /// No description provided for @customersSilentShort.
  ///
  /// In ar, this message translates to:
  /// **'بلا شراء'**
  String get customersSilentShort;

  /// No description provided for @customersBig.
  ///
  /// In ar, this message translates to:
  /// **'من الأكبر شراءً'**
  String get customersBig;

  /// No description provided for @customersBought.
  ///
  /// In ar, this message translates to:
  /// **'اشترى {v} في سنتين'**
  String customersBought(String v);

  /// No description provided for @customersBars.
  ///
  /// In ar, this message translates to:
  /// **'الشريط أيام الصمت، والعلامة فجوته المعتادة. والتوقف لا يعني أن العميل رحل: قد يكون أمره لم يُؤكد بعد، أو اشترى عبر شركة أخرى.'**
  String get customersBars;

  /// No description provided for @customersAllLapsed.
  ///
  /// In ar, this message translates to:
  /// **'كل من توقف ({n})'**
  String customersAllLapsed(int n);

  /// No description provided for @customersOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'تابِع من توقف بمهمة'**
  String get customersOwnTask;

  /// No description provided for @customersProposedNote.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها راصد العملاء من الحالات المفتوحة. لا تُنشأ حتى تعتمدها.'**
  String get customersProposedNote;

  /// No description provided for @customersRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الاقتراح، ولن يعود للحالات نفسها'**
  String get customersRejected;

  /// No description provided for @customersYear.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لم يشترِ أحد في السنة} one{عميل واحد اشترى في السنة} two{عميلان اشتريا في السنة} few{{n} عملاء اشتروا في السنة} many{{n} عميلاً اشتروا في السنة} other{{n} عميل اشتروا في السنة}}'**
  String customersYear(int n);

  /// No description provided for @customersSegUnknown.
  ///
  /// In ar, this message translates to:
  /// **'شرائح العملاء: غير متاحة'**
  String get customersSegUnknown;

  /// No description provided for @customersSegNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أوامر بيع مؤكدة باسم عميل في السنة الماضية. هذا صفر مقروء من المصدر.'**
  String get customersSegNone;

  /// No description provided for @customersSegNote.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}، والمجموع {v} قبل الضريبة. الشريط حصة الشريحة من المبيعات.'**
  String customersSegNote(String from, String to, String v);

  /// No description provided for @customersUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'منه {v} بلا عميل مسجل.'**
  String customersUnnamed(String v);

  /// No description provided for @customersCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 عميل} one{عميل واحد} two{عميلان} few{{n} عملاء} many{{n} عميلاً} other{{n} عميل}}'**
  String customersCount(int n);

  /// No description provided for @customersSegEmpty.
  ///
  /// In ar, this message translates to:
  /// **'بلا عملاء الآن: {names}'**
  String customersSegEmpty(String names);

  /// No description provided for @customersSubsNote.
  ///
  /// In ar, this message translates to:
  /// **'ما يحسبه أودو شهرياً على الاشتراكات الجارية. ليس «الإيراد المتكرر» في Hub ولا يُجمع معه.'**
  String get customersSubsNote;

  /// No description provided for @customersUnpriced.
  ///
  /// In ar, this message translates to:
  /// **'جارية بلا مبلغ في المصدر، خارج المجموع: {n}'**
  String customersUnpriced(int n);

  /// No description provided for @customersUndated.
  ///
  /// In ar, this message translates to:
  /// **'أُغلقت بلا يوم نهاية في المصدر، فلا تدخل في «انتهت»: {n}'**
  String customersUndated(int n);

  /// No description provided for @customersSourceNote.
  ///
  /// In ar, this message translates to:
  /// **'أوامر البيع المؤكدة كما استُوردت من أودو للقراءة، بلا ضريبة. لا يدخل فيها مستند مسجل في Hub.'**
  String get customersSourceNote;

  /// No description provided for @customersSales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات الشركة بحسب العميل'**
  String get customersSales;

  /// No description provided for @customersLast.
  ///
  /// In ar, this message translates to:
  /// **'آخر أمر {day}'**
  String customersLast(String day);

  /// No description provided for @customersOrders.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 أمر} one{أمر واحد} two{أمران} few{{n} أوامر} many{{n} أمراً} other{{n} أمر}}'**
  String customersOrders(int n);

  /// No description provided for @customersListEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء في هذه القائمة الآن.'**
  String get customersListEmpty;

  /// No description provided for @subsStarts.
  ///
  /// In ar, this message translates to:
  /// **'بدأ {day}'**
  String subsStarts(String day);

  /// No description provided for @subsEnds.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي {day}'**
  String subsEnds(String day);

  /// No description provided for @subsNoEnd.
  ///
  /// In ar, this message translates to:
  /// **'بلا نهاية'**
  String get subsNoEnd;

  /// No description provided for @subsNext.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة القادمة {day}'**
  String subsNext(String day);

  /// No description provided for @subsMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهرياً'**
  String get subsMonthly;

  /// No description provided for @booksPayments.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا دفعات} one{دفعة واحدة} two{دفعتان} few{{n} دفعات} many{{n} دفعة} other{{n} دفعة}}'**
  String booksPayments(int n);

  /// No description provided for @booksDocsN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{بلا مستندات} one{مستند واحد} two{مستندان} few{{n} مستندات} many{{n} مستنداً} other{{n} مستند}}'**
  String booksDocsN(int n);

  /// No description provided for @wfTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون الرقميون'**
  String get wfTitle;

  /// No description provided for @wfAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما بيدهم الآن، وما ينتظر إنساناً، والإيقاف'**
  String get wfAbout;

  /// No description provided for @wfIntro.
  ///
  /// In ar, this message translates to:
  /// **'يقرؤون ويكتبون مسودات، والقرار لإنسان.'**
  String get wfIntro;

  /// No description provided for @wfDigital.
  ///
  /// In ar, this message translates to:
  /// **'موظف رقمي'**
  String get wfDigital;

  /// No description provided for @wfOffAll.
  ///
  /// In ar, this message translates to:
  /// **'لا يعملون الآن: {why}'**
  String wfOffAll(String why);

  /// No description provided for @wfOff.
  ///
  /// In ar, this message translates to:
  /// **'لا يعمل الآن: {why}'**
  String wfOff(String why);

  /// No description provided for @wfHeldCompany.
  ///
  /// In ar, this message translates to:
  /// **'عمل الموظفين الرقميين في {company} موقوف'**
  String wfHeldCompany(String company);

  /// No description provided for @wfHeldAll.
  ///
  /// In ar, this message translates to:
  /// **'عمل كل الموظفين الرقميين موقوف'**
  String get wfHeldAll;

  /// No description provided for @wfHeldOne.
  ///
  /// In ar, this message translates to:
  /// **'عمله موقوف'**
  String get wfHeldOne;

  /// No description provided for @wfHeldWide.
  ///
  /// In ar, this message translates to:
  /// **'الإيقاف يشمل: {scope}'**
  String wfHeldWide(String scope);

  /// No description provided for @wfHeldBy.
  ///
  /// In ar, this message translates to:
  /// **'بأمر {by}'**
  String wfHeldBy(String by);

  /// No description provided for @wfLift.
  ///
  /// In ar, this message translates to:
  /// **'ارفع الإيقاف'**
  String get wfLift;

  /// No description provided for @wfLiftWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب رفع الإيقاف'**
  String get wfLiftWhy;

  /// No description provided for @wfLifted.
  ///
  /// In ar, this message translates to:
  /// **'رُفع الإيقاف'**
  String get wfLifted;

  /// No description provided for @wfWaiting.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر إنساناً'**
  String get wfWaiting;

  /// No description provided for @wfHiddenTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة لا تراها'**
  String get wfHiddenTask;

  /// No description provided for @wfCrew.
  ///
  /// In ar, this message translates to:
  /// **'من هم'**
  String get wfCrew;

  /// No description provided for @wfResponsible.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول: {name}'**
  String wfResponsible(String name);

  /// No description provided for @wfNoResponsible.
  ///
  /// In ar, this message translates to:
  /// **'لا مسؤول حتى تُعتمد شروطه'**
  String get wfNoResponsible;

  /// No description provided for @wfHeld.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get wfHeld;

  /// No description provided for @wfIdle.
  ///
  /// In ar, this message translates to:
  /// **'لا يعمل الآن'**
  String get wfIdle;

  /// No description provided for @wfNoWork.
  ///
  /// In ar, this message translates to:
  /// **'لا عمل بيده'**
  String get wfNoWork;

  /// No description provided for @wfWaitingN.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر إنساناً: {n}'**
  String wfWaitingN(int n);

  /// No description provided for @wfRetired.
  ///
  /// In ar, this message translates to:
  /// **'انتهى عملهم'**
  String get wfRetired;

  /// No description provided for @wfMonth.
  ///
  /// In ar, this message translates to:
  /// **'{v} هذا الشهر'**
  String wfMonth(String v);

  /// No description provided for @wfMonthOf.
  ///
  /// In ar, this message translates to:
  /// **'{v} هذا الشهر من سقف {cap}'**
  String wfMonthOf(String v, String cap);

  /// No description provided for @wfUsd.
  ///
  /// In ar, this message translates to:
  /// **'{v} دولار'**
  String wfUsd(String v);

  /// No description provided for @wfUnknownCalls.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا نداء بكلفة غير معلومة} one{نداء واحد بكلفة غير معلومة} two{نداءان بكلفة غير معلومة} few{{n} نداءات بكلفة غير معلومة} many{{n} نداءً بكلفة غير معلومة} other{{n} نداء بكلفة غير معلومة}}'**
  String wfUnknownCalls(int n);

  /// No description provided for @wfStop.
  ///
  /// In ar, this message translates to:
  /// **'أوقف عمله'**
  String get wfStop;

  /// No description provided for @wfStopWider.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف أوسع'**
  String get wfStopWider;

  /// No description provided for @wfStopTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف {who}'**
  String wfStopTitle(String who);

  /// No description provided for @wfStopWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإيقاف'**
  String get wfStopWhy;

  /// No description provided for @wfStopNow.
  ///
  /// In ar, this message translates to:
  /// **'أوقف الآن'**
  String get wfStopNow;

  /// No description provided for @wfStopped.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف العمل'**
  String get wfStopped;

  /// No description provided for @wfEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا موظف رقمي تراه'**
  String get wfEmpty;

  /// No description provided for @wfEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'تُفعَّل القدرة لكل شركة من مركز القدرات، ثم تُكتب شروطهم في Hub على الويب.'**
  String get wfEmptyHint;

  /// No description provided for @wfAt.
  ///
  /// In ar, this message translates to:
  /// **'{role} في {company}'**
  String wfAt(String role, String company);

  /// No description provided for @wfDraftTerms.
  ///
  /// In ar, this message translates to:
  /// **'شروط تنتظر الاعتماد، النسخة {n}'**
  String wfDraftTerms(int n);

  /// No description provided for @wfDraftMine.
  ///
  /// In ar, this message translates to:
  /// **'القرار فيها لك. تُقرأ وتُعتمد في Hub على الويب.'**
  String get wfDraftMine;

  /// No description provided for @wfDraftOther.
  ///
  /// In ar, this message translates to:
  /// **'تُعتمد في Hub على الويب، ولا يُعمل بها قبل ذلك.'**
  String get wfDraftOther;

  /// No description provided for @wfWork.
  ///
  /// In ar, this message translates to:
  /// **'عمله'**
  String get wfWork;

  /// No description provided for @wfNoRuns.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسند إليه مهمة بعد.'**
  String get wfNoRuns;

  /// No description provided for @wfRound.
  ///
  /// In ar, this message translates to:
  /// **'الجولة {n}'**
  String wfRound(int n);

  /// No description provided for @wfByItself.
  ///
  /// In ar, this message translates to:
  /// **'بدأها بنفسه'**
  String get wfByItself;

  /// No description provided for @wfTerms.
  ///
  /// In ar, this message translates to:
  /// **'شروطه السارية، النسخة {n}'**
  String wfTerms(int n);

  /// No description provided for @wfTermsReads.
  ///
  /// In ar, this message translates to:
  /// **'ما يقرؤه'**
  String get wfTermsReads;

  /// No description provided for @wfTermsLevel.
  ///
  /// In ar, this message translates to:
  /// **'مستوى الاستقلالية'**
  String get wfTermsLevel;

  /// No description provided for @wfTermsCadence.
  ///
  /// In ar, this message translates to:
  /// **'متى يبدأ بنفسه'**
  String get wfTermsCadence;

  /// No description provided for @wfTermsCap.
  ///
  /// In ar, this message translates to:
  /// **'سقف الكلفة'**
  String get wfTermsCap;

  /// No description provided for @wfTermsCaps.
  ///
  /// In ar, this message translates to:
  /// **'{run} للجولة، و{month} للشهر'**
  String wfTermsCaps(String run, String month);

  /// No description provided for @wfTermsGuide.
  ///
  /// In ar, this message translates to:
  /// **'توجيهات'**
  String get wfTermsGuide;

  /// No description provided for @wfTermsWritten.
  ///
  /// In ar, this message translates to:
  /// **'كُتبت بيد {by}'**
  String wfTermsWritten(String by);

  /// No description provided for @wfTermsApproved.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمدت بيد {by} في {day}'**
  String wfTermsApproved(String by, String day);

  /// No description provided for @wfCost.
  ///
  /// In ar, this message translates to:
  /// **'كلفته'**
  String get wfCost;

  /// No description provided for @wfCostTotal.
  ///
  /// In ar, this message translates to:
  /// **'منذ بدأ: {v}'**
  String wfCostTotal(String v);

  /// No description provided for @wfTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'عمل الموظف الرقمي'**
  String get wfTaskTitle;

  /// No description provided for @wfOpenTask.
  ///
  /// In ar, this message translates to:
  /// **'افتح المهمة'**
  String get wfOpenTask;

  /// No description provided for @wfAsked.
  ///
  /// In ar, this message translates to:
  /// **'طُلب منه إصلاح: {note}'**
  String wfAsked(String note);

  /// No description provided for @wfHiddenDraft.
  ///
  /// In ar, this message translates to:
  /// **'كتب مسودة من مصادر لا تراها أو لم تعد متاحة، فلا تُعرض لك.'**
  String get wfHiddenDraft;

  /// No description provided for @wfUntil.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام حتى {day}'**
  String wfUntil(String day);

  /// No description provided for @wfSources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get wfSources;

  /// No description provided for @wfNoSource.
  ///
  /// In ar, this message translates to:
  /// **'بلا مصدر'**
  String get wfNoSource;

  /// No description provided for @wfProposed.
  ///
  /// In ar, this message translates to:
  /// **'اقترح متابعة'**
  String get wfProposed;

  /// No description provided for @wfProposedWeb.
  ///
  /// In ar, this message translates to:
  /// **'يُعتمد الاقتراح أو يُرفض في Hub على الويب.'**
  String get wfProposedWeb;

  /// No description provided for @wfDecided.
  ///
  /// In ar, this message translates to:
  /// **'بقرار {name}'**
  String wfDecided(String name);

  /// No description provided for @wfRoundCost.
  ///
  /// In ar, this message translates to:
  /// **'كلفة الجولة {v}'**
  String wfRoundCost(String v);

  /// No description provided for @wfAccept.
  ///
  /// In ar, this message translates to:
  /// **'اقبلها وأكمل المهمة'**
  String get wfAccept;

  /// No description provided for @wfAcceptAsk.
  ///
  /// In ar, this message translates to:
  /// **'تقبل المسودة؟'**
  String get wfAcceptAsk;

  /// No description provided for @wfAcceptBody.
  ///
  /// In ar, this message translates to:
  /// **'تكتمل بها المهمة «{task}».'**
  String wfAcceptBody(String task);

  /// No description provided for @wfAcceptDo.
  ///
  /// In ar, this message translates to:
  /// **'اقبلها'**
  String get wfAcceptDo;

  /// No description provided for @wfAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قُبلت المسودة واكتملت المهمة'**
  String get wfAccepted;

  /// No description provided for @wfReturn.
  ///
  /// In ar, this message translates to:
  /// **'أعدها بسبب'**
  String get wfReturn;

  /// No description provided for @wfReturnWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما ينقصها؟'**
  String get wfReturnWhy;

  /// No description provided for @wfReturnDo.
  ///
  /// In ar, this message translates to:
  /// **'أعدها إليه'**
  String get wfReturnDo;

  /// No description provided for @wfReturned.
  ///
  /// In ar, this message translates to:
  /// **'أُعيدت إليه، وتبدأ جولة جديدة'**
  String get wfReturned;

  /// No description provided for @wfRestartWeb.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج إنساناً: يُعاد تشغيلها في Hub على الويب.'**
  String get wfRestartWeb;

  /// No description provided for @wfEarlier.
  ///
  /// In ar, this message translates to:
  /// **'الجولات السابقة'**
  String get wfEarlier;

  /// No description provided for @wfNoRounds.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأ جولة بعد'**
  String get wfNoRounds;

  /// No description provided for @wfNotDigital.
  ///
  /// In ar, this message translates to:
  /// **'هذه المهمة ليست عند موظف رقمي'**
  String get wfNotDigital;

  /// No description provided for @planTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخطة الاستراتيجية'**
  String get planTitle;

  /// No description provided for @planAbout.
  ///
  /// In ar, this message translates to:
  /// **'أين نحن منها اليوم، وما الذي تأخر، ومراجعتها'**
  String get planAbout;

  /// No description provided for @planAllCompanies.
  ///
  /// In ar, this message translates to:
  /// **'كل الشركات'**
  String get planAllCompanies;

  /// No description provided for @planNone.
  ///
  /// In ar, this message translates to:
  /// **'لا خطة بعد'**
  String get planNone;

  /// No description provided for @planWeb.
  ///
  /// In ar, this message translates to:
  /// **'تُكتب الخطة وتُعتمد في Hub على الويب.'**
  String get planWeb;

  /// No description provided for @planAll.
  ///
  /// In ar, this message translates to:
  /// **'الخطط'**
  String get planAll;

  /// No description provided for @planOthers.
  ///
  /// In ar, this message translates to:
  /// **'مسودات وخطط انتهت'**
  String get planOthers;

  /// No description provided for @planVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة {n}'**
  String planVersion(int n);

  /// No description provided for @planOwner.
  ///
  /// In ar, this message translates to:
  /// **'صاحبها {name}'**
  String planOwner(String name);

  /// No description provided for @planGone.
  ///
  /// In ar, this message translates to:
  /// **'مضى من المدة {n}٪'**
  String planGone(String n);

  /// No description provided for @planAim.
  ///
  /// In ar, this message translates to:
  /// **'إلى أين'**
  String get planAim;

  /// No description provided for @planDraft.
  ///
  /// In ar, this message translates to:
  /// **'هذه مسودة لم تُعتمد، وأرقامها من السجلات الآن.'**
  String get planDraft;

  /// No description provided for @planWaiting.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة تنتظر الاعتماد، وأرقامها من السجلات الآن.'**
  String get planWaiting;

  /// No description provided for @planEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت هذه الخطة، وما فيها للقراءة.'**
  String get planEnded;

  /// No description provided for @planLate.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي تأخر'**
  String get planLate;

  /// No description provided for @planRest.
  ///
  /// In ar, this message translates to:
  /// **'بقية الخطة'**
  String get planRest;

  /// No description provided for @planLines.
  ///
  /// In ar, this message translates to:
  /// **'ما في الخطة'**
  String get planLines;

  /// No description provided for @planScale.
  ///
  /// In ar, this message translates to:
  /// **'الشريط ما تحقق، والعلامة ما كان يُنتظر لو مضى العمل بالتساوي.'**
  String get planScale;

  /// No description provided for @planPct.
  ///
  /// In ar, this message translates to:
  /// **'تحقق {n}٪'**
  String planPct(String n);

  /// No description provided for @planPctExpected.
  ///
  /// In ar, this message translates to:
  /// **'تحقق {n}٪، والمنتظر {m}٪'**
  String planPctExpected(String n, String m);

  /// No description provided for @planPct1.
  ///
  /// In ar, this message translates to:
  /// **'{n}٪'**
  String planPct1(String n);

  /// No description provided for @planOf.
  ///
  /// In ar, this message translates to:
  /// **'{value} من {target}'**
  String planOf(String value, String target);

  /// No description provided for @planDue.
  ///
  /// In ar, this message translates to:
  /// **'موعده {day}'**
  String planDue(String day);

  /// No description provided for @planWasDue.
  ///
  /// In ar, this message translates to:
  /// **'كان موعده {day}'**
  String planWasDue(String day);

  /// No description provided for @planStarts.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ {day}'**
  String planStarts(String day);

  /// No description provided for @planSaid.
  ///
  /// In ar, this message translates to:
  /// **'لماذا: {why}'**
  String planSaid(String why);

  /// No description provided for @planHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف حُسب'**
  String get planHow;

  /// No description provided for @planMeasured.
  ///
  /// In ar, this message translates to:
  /// **'مقيس'**
  String get planMeasured;

  /// No description provided for @planByHand.
  ///
  /// In ar, this message translates to:
  /// **'كُتب باليد'**
  String get planByHand;

  /// No description provided for @planMixed.
  ///
  /// In ar, this message translates to:
  /// **'بعضه مقيس وبعضه كُتب باليد'**
  String get planMixed;

  /// No description provided for @planChanged.
  ///
  /// In ar, this message translates to:
  /// **'آخر تعديل {day}'**
  String planChanged(String day);

  /// No description provided for @planAsOf.
  ///
  /// In ar, this message translates to:
  /// **'حتى {day}'**
  String planAsOf(String day);

  /// No description provided for @planProject.
  ///
  /// In ar, this message translates to:
  /// **'المشروع: {name}'**
  String planProject(String name);

  /// No description provided for @planParts.
  ///
  /// In ar, this message translates to:
  /// **'النتائج التي يُحسب منها'**
  String get planParts;

  /// No description provided for @planPart.
  ///
  /// In ar, this message translates to:
  /// **'{value} الآن، من {start} إلى {target}'**
  String planPart(String value, String start, String target);

  /// No description provided for @planPartNew.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت بعد الاعتماد، ولا تُحسب'**
  String get planPartNew;

  /// No description provided for @planPartWeight.
  ///
  /// In ar, this message translates to:
  /// **'وزنها {n}'**
  String planPartWeight(String n);

  /// No description provided for @planOpenGoal.
  ///
  /// In ar, this message translates to:
  /// **'افتح الهدف'**
  String get planOpenGoal;

  /// No description provided for @planOpenProject.
  ///
  /// In ar, this message translates to:
  /// **'افتح المشروع'**
  String get planOpenProject;

  /// No description provided for @planReviewDue.
  ///
  /// In ar, this message translates to:
  /// **'حان موعد المراجعة'**
  String get planReviewDue;

  /// No description provided for @planReviewStart.
  ///
  /// In ar, this message translates to:
  /// **'راجع الخطة'**
  String get planReviewStart;

  /// No description provided for @planReviewToday.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مراجعة اليوم'**
  String get planReviewToday;

  /// No description provided for @planReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'تُحفظ أرقام اليوم كما هي، وتبقى للمقارنة.'**
  String get planReviewNote;

  /// No description provided for @planReviewWas.
  ///
  /// In ar, this message translates to:
  /// **'كان موعدها {day}.'**
  String planReviewWas(String day);

  /// No description provided for @planReviewNext.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القادمة {day}.'**
  String planReviewNext(String day);

  /// No description provided for @planReviewNoDate.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد موعد للمراجعة القادمة.'**
  String get planReviewNoDate;

  /// No description provided for @planReviews.
  ///
  /// In ar, this message translates to:
  /// **'المراجعات'**
  String get planReviews;

  /// No description provided for @planReviewsNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تُراجَع بعد.'**
  String get planReviewsNone;

  /// No description provided for @planReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الخطة'**
  String get planReviewTitle;

  /// No description provided for @planReviewOf.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة {day}'**
  String planReviewOf(String day);

  /// No description provided for @planReviewFixed.
  ///
  /// In ar, this message translates to:
  /// **'بأرقام ذلك اليوم، ولا تُعدَّل.'**
  String get planReviewFixed;

  /// No description provided for @planWhy.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تأخر؟'**
  String get planWhy;

  /// No description provided for @planWhyMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب لماذا تأخر'**
  String get planWhyMissing;

  /// No description provided for @planSummary.
  ///
  /// In ar, this message translates to:
  /// **'خلاصة المراجعة'**
  String get planSummary;

  /// No description provided for @planSummaryHint.
  ///
  /// In ar, this message translates to:
  /// **'ما خرجتم به، إن وُجد'**
  String get planSummaryHint;

  /// No description provided for @planNextHead.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة التالية'**
  String get planNextHead;

  /// No description provided for @planNextOn.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة التالية {day}.'**
  String planNextOn(String day);

  /// No description provided for @planNextLater.
  ///
  /// In ar, this message translates to:
  /// **'اختر يوماً بعد اليوم.'**
  String get planNextLater;

  /// No description provided for @planSetNext.
  ///
  /// In ar, this message translates to:
  /// **'حدد موعدها'**
  String get planSetNext;

  /// No description provided for @planNoNext.
  ///
  /// In ar, this message translates to:
  /// **'بلا موعد'**
  String get planNoNext;

  /// No description provided for @planSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ المراجعة'**
  String get planSave;

  /// No description provided for @planSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت المراجعة'**
  String get planSaved;

  /// No description provided for @planMoved.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت أرقام الخطة. اكتب لماذا تأخر ما أُضيف.'**
  String get planMoved;

  /// No description provided for @planCannotReview.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة تُسجَّل الآن.'**
  String get planCannotReview;

  /// No description provided for @planDecision.
  ///
  /// In ar, this message translates to:
  /// **'القرار'**
  String get planDecision;

  /// No description provided for @planNoDecision.
  ///
  /// In ar, this message translates to:
  /// **'لا قرار يظهر لك على هذه المراجعة.'**
  String get planNoDecision;

  /// No description provided for @planBuilt.
  ///
  /// In ar, this message translates to:
  /// **'على ماذا بُنيت'**
  String get planBuilt;

  /// No description provided for @planAnalysis.
  ///
  /// In ar, this message translates to:
  /// **'في التحليل {n} من البنود، منها {m} بدليل يمكن فتحه. الباقي رأي أو بلا دليل.'**
  String planAnalysis(int n, int m);

  /// No description provided for @planNoAnalysis.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب تحليل بعد.'**
  String get planNoAnalysis;

  /// No description provided for @planAround.
  ///
  /// In ar, this message translates to:
  /// **'ما حولنا'**
  String get planAround;

  /// No description provided for @hoursN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 ساعة} one{ساعة واحدة} two{ساعتان} few{{n} ساعات} many{{n} ساعة} other{{n} ساعة}}'**
  String hoursN(int n);

  /// No description provided for @minutesN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{0 دقيقة} one{دقيقة واحدة} two{دقيقتان} few{{n} دقائق} many{{n} دقيقة} other{{n} دقيقة}}'**
  String minutesN(int n);

  /// No description provided for @hoursMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{h} و{m}'**
  String hoursMinutes(String h, String m);

  /// No description provided for @dutiesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الامتثال والالتزامات'**
  String get dutiesTitle;

  /// No description provided for @dutiesAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما فات موعده، وما ينقصه دليل، والمخاطر'**
  String get dutiesAbout;

  /// No description provided for @dutyTabWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get dutyTabWeek;

  /// No description provided for @dutyTabAll.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات'**
  String get dutyTabAll;

  /// No description provided for @dutyTabRisks.
  ///
  /// In ar, this message translates to:
  /// **'المخاطر'**
  String get dutyTabRisks;

  /// No description provided for @dutyWeekHead.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج قراراً هذا الأسبوع'**
  String get dutyWeekHead;

  /// No description provided for @dutyWeekClear.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء متأخر ولا مستحق خلال أسبوع.'**
  String get dutyWeekClear;

  /// No description provided for @dutyWeekBlank.
  ///
  /// In ar, this message translates to:
  /// **'ولم يُسجَّل لهذه الشركة التزام ولا خطر بعد.'**
  String get dutyWeekBlank;

  /// No description provided for @dutyIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'ما لم يكتمل'**
  String get dutyIncomplete;

  /// No description provided for @dutyAsk.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب: {act}'**
  String dutyAsk(String act);

  /// No description provided for @dutyOwner.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول: {name}'**
  String dutyOwner(String name);

  /// No description provided for @dutyAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get dutyAll;

  /// No description provided for @dutyJudged.
  ///
  /// In ar, this message translates to:
  /// **'يحكم Hub بالحال من الدليل وسريانه والموعد، لا مما كُتب في السجل.'**
  String get dutyJudged;

  /// No description provided for @dutyNone.
  ///
  /// In ar, this message translates to:
  /// **'لا التزامات مسجَّلة لهذه الشركة.'**
  String get dutyNone;

  /// No description provided for @dutyNoneHere.
  ///
  /// In ar, this message translates to:
  /// **'لا التزام في هذه الحال.'**
  String get dutyNoneHere;

  /// No description provided for @dutyEvery.
  ///
  /// In ar, this message translates to:
  /// **'يتكرر {n, plural, one{كل شهر} two{كل شهرين} few{كل {n} أشهر} many{كل {n} شهراً} other{كل {n} شهر}}'**
  String dutyEvery(int n);

  /// No description provided for @dutyWebOnly.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات العمل والتقويم في Hub على الويب.'**
  String get dutyWebOnly;

  /// No description provided for @dutyOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'تابِع ما يحتاج عملاً بمهمة'**
  String get dutyOwnTask;

  /// No description provided for @dutyProposedNote.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها الراصد الصباحي مما في هذه الشاشة. لا تُنشأ حتى تعتمدها.'**
  String get dutyProposedNote;

  /// No description provided for @riskNone.
  ///
  /// In ar, this message translates to:
  /// **'لا خطر مفتوحاً مسجَّلاً لهذه الشركة.'**
  String get riskNone;

  /// No description provided for @riskExposure.
  ///
  /// In ar, this message translates to:
  /// **'التعرض المعروف'**
  String get riskExposure;

  /// No description provided for @riskNoAmount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{خطر واحد لا يُعرف مبلغه.} two{خطران لا يُعرف مبلغهما.} few{{n} مخاطر لا يُعرف مبلغها.} many{{n} خطراً لا يُعرف مبلغها.} other{{n} خطر لا يُعرف مبلغها.}}'**
  String riskNoAmount(int n);

  /// No description provided for @riskApart.
  ///
  /// In ar, this message translates to:
  /// **'كل عملة وحدها، بلا تحويل.'**
  String get riskApart;

  /// No description provided for @riskScore.
  ///
  /// In ar, this message translates to:
  /// **'{n} من 16، {band}'**
  String riskScore(int n, String band);

  /// No description provided for @riskUnscored.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقيَّم'**
  String get riskUnscored;

  /// No description provided for @riskWeighed.
  ///
  /// In ar, this message translates to:
  /// **'الاحتمال {likelihood}، والأثر {severity}'**
  String riskWeighed(String likelihood, String severity);

  /// No description provided for @riskNoBasis.
  ///
  /// In ar, this message translates to:
  /// **'بلا بيان مصدره'**
  String get riskNoBasis;

  /// No description provided for @riskControls.
  ///
  /// In ar, this message translates to:
  /// **'الضوابط: {text}'**
  String riskControls(String text);

  /// No description provided for @riskReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعته {day}'**
  String riskReview(String day);

  /// No description provided for @riskReviewWas.
  ///
  /// In ar, this message translates to:
  /// **'كانت مراجعته {day}'**
  String riskReviewWas(String day);

  /// No description provided for @riskShown.
  ///
  /// In ar, this message translates to:
  /// **'يظهر {n} من {total}، والأعلى درجة أولاً.'**
  String riskShown(int n, int total);

  /// No description provided for @dutyPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدليل والحالة'**
  String get dutyPageTitle;

  /// No description provided for @riskPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما يثبت معالجة الخطر'**
  String get riskPageTitle;

  /// No description provided for @dutyImpact.
  ///
  /// In ar, this message translates to:
  /// **'ما يترتب على مخالفته'**
  String get dutyImpact;

  /// No description provided for @dutySource.
  ///
  /// In ar, this message translates to:
  /// **'مصدره {text}'**
  String dutySource(String text);

  /// No description provided for @proofHead.
  ///
  /// In ar, this message translates to:
  /// **'الأدلة'**
  String get proofHead;

  /// No description provided for @proofNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسند إليه دليل بعد.'**
  String get proofNone;

  /// No description provided for @proofWithheld.
  ///
  /// In ar, this message translates to:
  /// **'وله دليل لا تسمح صلاحيتك بعرضه.'**
  String get proofWithheld;

  /// No description provided for @proofDated.
  ///
  /// In ar, this message translates to:
  /// **'مؤرخ {day}'**
  String proofDated(String day);

  /// No description provided for @proofAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُسند {day}'**
  String proofAdded(String day);

  /// No description provided for @proofValid.
  ///
  /// In ar, this message translates to:
  /// **'سارٍ حتى {day}'**
  String proofValid(String day);

  /// No description provided for @proofNoEnd.
  ///
  /// In ar, this message translates to:
  /// **'بلا تاريخ انتهاء'**
  String get proofNoEnd;

  /// No description provided for @proofAdd.
  ///
  /// In ar, this message translates to:
  /// **'أسند دليلاً'**
  String get proofAdd;

  /// No description provided for @proofOpenRecord.
  ///
  /// In ar, this message translates to:
  /// **'افتح السجل'**
  String get proofOpenRecord;

  /// No description provided for @proofWeb.
  ///
  /// In ar, this message translates to:
  /// **'سحب دليل، أو ربط سجل دليلاً، من Hub على الويب.'**
  String get proofWeb;

  /// No description provided for @riskClosure.
  ///
  /// In ar, this message translates to:
  /// **'لا يُغلق خطر بلا دليل على أنه زال أو خفّ.'**
  String get riskClosure;

  /// No description provided for @proofFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'إسناد دليل'**
  String get proofFormTitle;

  /// No description provided for @proofFile.
  ///
  /// In ar, this message translates to:
  /// **'الملف'**
  String get proofFile;

  /// No description provided for @proofFileOther.
  ///
  /// In ar, this message translates to:
  /// **'اختر غيره'**
  String get proofFileOther;

  /// No description provided for @proofFileMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر الملف أولاً'**
  String get proofFileMissing;

  /// No description provided for @proofIssued.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الوثيقة'**
  String get proofIssued;

  /// No description provided for @proofUntil.
  ///
  /// In ar, this message translates to:
  /// **'سارٍ حتى'**
  String get proofUntil;

  /// No description provided for @proofDatesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أحدهما على الأقل: ملف بلا تاريخ لا يُعد دليلاً.'**
  String get proofDatesHint;

  /// No description provided for @proofDateMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ الوثيقة أو تاريخ انتهائها'**
  String get proofDateMissing;

  /// No description provided for @proofIssuedLate.
  ///
  /// In ar, this message translates to:
  /// **'لا يكون بعد اليوم'**
  String get proofIssuedLate;

  /// No description provided for @proofUntilPast.
  ///
  /// In ar, this message translates to:
  /// **'انتهى سريانه، فلا يُحتسب دليلاً سارياً.'**
  String get proofUntilPast;

  /// No description provided for @proofNextDue.
  ///
  /// In ar, this message translates to:
  /// **'الموعد القادم للالتزام'**
  String get proofNextDue;

  /// No description provided for @proofNextHint.
  ///
  /// In ar, this message translates to:
  /// **'إن جدّدته: ينتقل موعد الالتزام إلى هذا اليوم.'**
  String get proofNextHint;

  /// No description provided for @proofNextLater.
  ///
  /// In ar, this message translates to:
  /// **'يكون بعد اليوم'**
  String get proofNextLater;

  /// No description provided for @proofNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get proofNote;

  /// No description provided for @proofSend.
  ///
  /// In ar, this message translates to:
  /// **'أسند الملف'**
  String get proofSend;

  /// No description provided for @proofSaved.
  ///
  /// In ar, this message translates to:
  /// **'أُسند الملف دليلاً'**
  String get proofSaved;

  /// No description provided for @proofNoAccess.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتحها. تحقق من إذن التطبيق في إعدادات الجهاز.'**
  String get proofNoAccess;

  /// No description provided for @proofTooBig.
  ///
  /// In ar, this message translates to:
  /// **'الملف أكبر مما يُرفع دفعة واحدة. اختر نسخة أصغر.'**
  String get proofTooBig;

  /// No description provided for @proofCannot.
  ///
  /// In ar, this message translates to:
  /// **'إسناد الدليل ليس من صلاحيتك.'**
  String get proofCannot;

  /// No description provided for @contTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطط الاستمرارية'**
  String get contTitle;

  /// No description provided for @contAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما يُفعل حين تتعطل خدمة، وآخر تمرين عليه'**
  String get contAbout;

  /// No description provided for @contNone.
  ///
  /// In ar, this message translates to:
  /// **'لا خطة استمرارية لهذه الشركة.'**
  String get contNone;

  /// No description provided for @contWeb.
  ///
  /// In ar, this message translates to:
  /// **'تُكتب الخطة وتُعتمد في Hub على الويب.'**
  String get contWeb;

  /// No description provided for @contPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة الاستمرارية'**
  String get contPlan;

  /// No description provided for @contRto.
  ///
  /// In ar, this message translates to:
  /// **'زمن التعافي'**
  String get contRto;

  /// No description provided for @contRpo.
  ///
  /// In ar, this message translates to:
  /// **'أقصى فقد للبيانات'**
  String get contRpo;

  /// No description provided for @contEvery.
  ///
  /// In ar, this message translates to:
  /// **'بين تمرين وآخر'**
  String get contEvery;

  /// No description provided for @contNext.
  ///
  /// In ar, this message translates to:
  /// **'التمرين القادم {day}'**
  String contNext(String day);

  /// No description provided for @contNextWas.
  ///
  /// In ar, this message translates to:
  /// **'كان موعد تمرينها {day}'**
  String contNextWas(String day);

  /// No description provided for @contLast.
  ///
  /// In ar, this message translates to:
  /// **'آخر تمرين {day}: {outcome}'**
  String contLast(String day, String outcome);

  /// No description provided for @contNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تُتمرَّن بعد'**
  String get contNever;

  /// No description provided for @contDeps.
  ///
  /// In ar, this message translates to:
  /// **'تعتمد على'**
  String get contDeps;

  /// No description provided for @contDepsNote.
  ///
  /// In ar, this message translates to:
  /// **'الشريط زمن تعافي كل اعتمادية، والعلامة زمن الخطة.'**
  String get contDepsNote;

  /// No description provided for @contSlower.
  ///
  /// In ar, this message translates to:
  /// **'أبطأ من الخطة'**
  String get contSlower;

  /// No description provided for @contDepNoTime.
  ///
  /// In ar, this message translates to:
  /// **'زمن تعافيها غير مكتوب'**
  String get contDepNoTime;

  /// No description provided for @contDepsHidden.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{وواحدة لا تظهر لحسابك.} two{واثنتان لا تظهران لحسابك.} few{و{n} لا تظهر لحسابك.} many{و{n} لا تظهر لحسابك.} other{و{n} لا تظهر لحسابك.}}'**
  String contDepsHidden(int n);

  /// No description provided for @contDepsNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُربط بها شيء.'**
  String get contDepsNone;

  /// No description provided for @contSlowerN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{اعتمادية واحدة أبطأ من الخطة} two{اعتماديتان أبطأ من الخطة} few{{n} اعتماديات أبطأ من الخطة} many{{n} اعتمادية أبطأ من الخطة} other{{n} اعتمادية أبطأ من الخطة}}'**
  String contSlowerN(int n);

  /// No description provided for @contHidden.
  ///
  /// In ar, this message translates to:
  /// **'محجوب عنك'**
  String get contHidden;

  /// No description provided for @contExercises.
  ///
  /// In ar, this message translates to:
  /// **'التمارين'**
  String get contExercises;

  /// No description provided for @contOnVersion.
  ///
  /// In ar, this message translates to:
  /// **'على النسخة {n}'**
  String contOnVersion(int n);

  /// No description provided for @contTook.
  ///
  /// In ar, this message translates to:
  /// **'زمن العودة: {time}'**
  String contTook(String time);

  /// No description provided for @contInTime.
  ///
  /// In ar, this message translates to:
  /// **'ضمن زمن الخطة'**
  String get contInTime;

  /// No description provided for @contOverTime.
  ///
  /// In ar, this message translates to:
  /// **'أبطأ من زمن الخطة'**
  String get contOverTime;

  /// No description provided for @contFound.
  ///
  /// In ar, this message translates to:
  /// **'ما كشفه: {text}'**
  String contFound(String text);

  /// No description provided for @contRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجّل تمريناً'**
  String get contRecord;

  /// No description provided for @contDraft.
  ///
  /// In ar, this message translates to:
  /// **'لم تُعتمد بعد، فلا يُرجع إليها ولا يُسجَّل تمرين عليها.'**
  String get contDraft;

  /// No description provided for @exTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تمرين'**
  String get exTitle;

  /// No description provided for @exDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم التمرين'**
  String get exDay;

  /// No description provided for @exKind.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get exKind;

  /// No description provided for @exOutcome.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get exOutcome;

  /// No description provided for @exKindMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر النوع'**
  String get exKindMissing;

  /// No description provided for @exOutcomeMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر النتيجة'**
  String get exOutcomeMissing;

  /// No description provided for @exTook.
  ///
  /// In ar, this message translates to:
  /// **'بعد كم عاد العمل'**
  String get exTook;

  /// No description provided for @exTookHint.
  ///
  /// In ar, this message translates to:
  /// **'اتركه فارغاً إن لم يُقس.'**
  String get exTookHint;

  /// No description provided for @exHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات'**
  String get exHours;

  /// No description provided for @exMinutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق'**
  String get exMinutes;

  /// No description provided for @exTableNote.
  ///
  /// In ar, this message translates to:
  /// **'تمرين الطاولة لا يقيس زمن التعافي.'**
  String get exTableNote;

  /// No description provided for @exFound.
  ///
  /// In ar, this message translates to:
  /// **'ما كشفه'**
  String get exFound;

  /// No description provided for @exFoundMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما الذي لم ينجح'**
  String get exFoundMissing;

  /// No description provided for @exTask.
  ///
  /// In ar, this message translates to:
  /// **'افتح مهمة لما كشفه'**
  String get exTask;

  /// No description provided for @exSave.
  ///
  /// In ar, this message translates to:
  /// **'سجّل النتيجة'**
  String get exSave;

  /// No description provided for @exSaved.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل التمرين'**
  String get exSaved;

  /// No description provided for @exSavedTask.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل التمرين وفُتحت مهمة لما كشفه'**
  String get exSavedTask;

  /// No description provided for @exCannot.
  ///
  /// In ar, this message translates to:
  /// **'يسجّل التمرين من يملك تعديل الخطة، بعد اعتمادها.'**
  String get exCannot;

  /// No description provided for @dutyNow.
  ///
  /// In ar, this message translates to:
  /// **'حاله الآن: {state}'**
  String dutyNow(String state);

  /// No description provided for @contNow.
  ///
  /// In ar, this message translates to:
  /// **'حالها الآن: {state}'**
  String contNow(String state);

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {n, plural, one{يوم} two{يومين} few{{n} أيام} many{{n} يوماً} other{{n} يوم}}'**
  String daysAgo(int n);

  /// No description provided for @kindDuty.
  ///
  /// In ar, this message translates to:
  /// **'التزام'**
  String get kindDuty;

  /// No description provided for @kindRisk.
  ///
  /// In ar, this message translates to:
  /// **'خطر'**
  String get kindRisk;

  /// No description provided for @kindApproval.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get kindApproval;

  /// No description provided for @kindContract.
  ///
  /// In ar, this message translates to:
  /// **'عقد'**
  String get kindContract;

  /// No description provided for @contOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'تابِع الخطط بمهمة'**
  String get contOwnTask;

  /// No description provided for @contVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة المعتمدة'**
  String get contVersion;

  /// No description provided for @contUnwritten.
  ///
  /// In ar, this message translates to:
  /// **'غير مكتوب'**
  String get contUnwritten;

  /// No description provided for @exTaskDue.
  ///
  /// In ar, this message translates to:
  /// **'موعد المهمة'**
  String get exTaskDue;

  /// No description provided for @riskNow.
  ///
  /// In ar, this message translates to:
  /// **'درجته: {score}'**
  String riskNow(String score);

  /// No description provided for @riskAmount.
  ///
  /// In ar, this message translates to:
  /// **'مبلغه: {why}'**
  String riskAmount(String why);

  /// No description provided for @contRtoIs.
  ///
  /// In ar, this message translates to:
  /// **'زمن التعافي: {time}'**
  String contRtoIs(String time);

  /// No description provided for @exFoundForTask.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما كشفه لتُفتح له مهمة'**
  String get exFoundForTask;

  /// No description provided for @customersListUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرف من في هذه القائمة بعد'**
  String get customersListUnknown;

  /// No description provided for @payBankDocument.
  ///
  /// In ar, this message translates to:
  /// **'المسجل على المستند'**
  String get payBankDocument;

  /// No description provided for @payBankNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا حساب'**
  String get payBankNone;

  /// No description provided for @payBankNoneHint.
  ///
  /// In ar, this message translates to:
  /// **'لا يتغير رصيد أي حساب'**
  String get payBankNoneHint;

  /// No description provided for @payBankHidden.
  ///
  /// In ar, this message translates to:
  /// **'حساب المستند لا يظهر لك. إن لم تختر غيره سُجّلت الدفعة عليه.'**
  String get payBankHidden;

  /// No description provided for @mfaNoPhone.
  ///
  /// In ar, this message translates to:
  /// **'ليس معي الهاتف'**
  String get mfaNoPhone;

  /// No description provided for @mfaUseApp.
  ///
  /// In ar, this message translates to:
  /// **'استعمال رمز التطبيق'**
  String get mfaUseApp;

  /// No description provided for @mfaRecovery.
  ///
  /// In ar, this message translates to:
  /// **'رمز استرداد من قائمتك'**
  String get mfaRecovery;

  /// No description provided for @mfaRecoveryHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمزاً من رموز الاسترداد التي حفظتها. كل رمز يعمل مرة واحدة.'**
  String get mfaRecoveryHint;

  /// No description provided for @mfaRecoveryShort.
  ///
  /// In ar, this message translates to:
  /// **'الرمز عشر خانات'**
  String get mfaRecoveryShort;

  /// No description provided for @mfaRecoveryBad.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز غير صحيح أو استُعمل من قبل. جرّب رمزاً آخر من قائمتك.'**
  String get mfaRecoveryBad;

  /// No description provided for @mfaRecoverySubmit.
  ///
  /// In ar, this message translates to:
  /// **'دخول برمز الاسترداد'**
  String get mfaRecoverySubmit;

  /// No description provided for @approvalTabQueue.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار قراري {n}'**
  String approvalTabQueue(int n);

  /// No description provided for @approvalTabMine.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي {n}'**
  String approvalTabMine(int n);

  /// No description provided for @approvalMineEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا طلب لك ينتظر قراراً'**
  String get approvalMineEmpty;

  /// No description provided for @approvalTurnAt.
  ///
  /// In ar, this message translates to:
  /// **'الدور عند {who}'**
  String approvalTurnAt(String who);

  /// No description provided for @approvalExpires.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي في {date} إن لم يُحسم'**
  String approvalExpires(String date);

  /// No description provided for @approvalInsteadTitle.
  ///
  /// In ar, this message translates to:
  /// **'توافق مكان {who}؟'**
  String approvalInsteadTitle(String who);

  /// No description provided for @approvalInsteadBody.
  ///
  /// In ar, this message translates to:
  /// **'الدور ليس دورك. تُسجل موافقتك باسمك في هذه الخطوة، وينتقل الطلب إلى من يليها.'**
  String get approvalInsteadBody;

  /// No description provided for @approvalInsteadAction.
  ///
  /// In ar, this message translates to:
  /// **'وافق على هذه الخطوة'**
  String get approvalInsteadAction;

  /// No description provided for @approvalInsteadOf.
  ///
  /// In ar, this message translates to:
  /// **'الدور عند {who}. موافقتك هنا تأخذ هذه الخطوة.'**
  String approvalInsteadOf(String who);

  /// No description provided for @approvalWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب الطلب'**
  String get approvalWithdraw;

  /// No description provided for @approvalWithdrawNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get approvalWithdrawNote;

  /// No description provided for @approvalWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سُحب الطلب، ولن يُنفذ منه شيء'**
  String get approvalWithdrawn;

  /// No description provided for @approvalTakeBackStep.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع موافقتي'**
  String get approvalTakeBackStep;

  /// No description provided for @approvalTakeBack.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع القرار'**
  String get approvalTakeBack;

  /// No description provided for @approvalTakeBackWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب الاسترجاع'**
  String get approvalTakeBackWhy;

  /// No description provided for @approvalTakenBack.
  ///
  /// In ar, this message translates to:
  /// **'عاد الطلب ينتظر القرار'**
  String get approvalTakenBack;

  /// No description provided for @approvalStepTaken.
  ///
  /// In ar, this message translates to:
  /// **'وافقت على خطوتك، وينتظر {who}'**
  String approvalStepTaken(String who);

  /// No description provided for @approvalStepTakenOn.
  ///
  /// In ar, this message translates to:
  /// **'وافقت على خطوتك، وينتظر الطلب من بعدك'**
  String get approvalStepTakenOn;

  /// No description provided for @approvalClosedWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'مسحوب'**
  String get approvalClosedWithdrawn;

  /// No description provided for @approvalClosedReplaced.
  ///
  /// In ar, this message translates to:
  /// **'حل محله أحدث'**
  String get approvalClosedReplaced;

  /// No description provided for @approvalClosedExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلته'**
  String get approvalClosedExpired;

  /// No description provided for @approvalNewer.
  ///
  /// In ar, this message translates to:
  /// **'فتح الطلب الأحدث'**
  String get approvalNewer;

  /// No description provided for @approvalChanges.
  ///
  /// In ar, this message translates to:
  /// **'ما سيتغير'**
  String get approvalChanges;

  /// No description provided for @approvalNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get approvalNow;

  /// No description provided for @approvalAfter.
  ///
  /// In ar, this message translates to:
  /// **'يصير'**
  String get approvalAfter;

  /// No description provided for @approvalHiddenChanges.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{} one{حقل آخر لا يظهر لك} two{حقلان آخران لا يظهران لك} few{{n} حقول أخرى لا تظهر لك} many{{n} حقلاً آخر لا يظهر لك} other{{n} حقل آخر لا يظهر لك}}'**
  String approvalHiddenChanges(int n);

  /// No description provided for @approvalChain.
  ///
  /// In ar, this message translates to:
  /// **'الموافقون بالترتيب'**
  String get approvalChain;

  /// No description provided for @approvalStepYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get approvalStepYou;

  /// No description provided for @approvalStepDone.
  ///
  /// In ar, this message translates to:
  /// **'وافق'**
  String get approvalStepDone;

  /// No description provided for @approvalStepBy.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة من {who}'**
  String approvalStepBy(String who);

  /// No description provided for @approvalStepNow.
  ///
  /// In ar, this message translates to:
  /// **'الدور هنا'**
  String get approvalStepNow;

  /// No description provided for @approvalStepUnable.
  ///
  /// In ar, this message translates to:
  /// **'الدور هنا، ولا يملك هذا الحساب القرار الآن'**
  String get approvalStepUnable;

  /// No description provided for @approvalStepWait.
  ///
  /// In ar, this message translates to:
  /// **'لم يحن الدور بعد'**
  String get approvalStepWait;

  /// No description provided for @approvalStepNo.
  ///
  /// In ar, this message translates to:
  /// **'رُفض هنا'**
  String get approvalStepNo;

  /// No description provided for @approvalStepNoBy.
  ///
  /// In ar, this message translates to:
  /// **'رفضه {who}'**
  String approvalStepNoBy(String who);

  /// No description provided for @approvalStepClosed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق الطلب عند هذه الخطوة'**
  String get approvalStepClosed;

  /// No description provided for @approvalHistory.
  ///
  /// In ar, this message translates to:
  /// **'سيرة الطلب'**
  String get approvalHistory;

  /// No description provided for @approvalHistoryAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض السيرة كاملة ({n})'**
  String approvalHistoryAll(int n);

  /// No description provided for @notifEscalated.
  ///
  /// In ar, this message translates to:
  /// **'صعد إليك'**
  String get notifEscalated;

  /// No description provided for @notifResolved.
  ///
  /// In ar, this message translates to:
  /// **'زال سبب هذا التنبيه.'**
  String get notifResolved;

  /// No description provided for @notifFollowedBy.
  ///
  /// In ar, this message translates to:
  /// **'يتابعه {who}، {when}.'**
  String notifFollowedBy(String who, String when);

  /// No description provided for @notifFollowerGone.
  ///
  /// In ar, this message translates to:
  /// **'حساب لم يعد موجوداً'**
  String get notifFollowerGone;

  /// No description provided for @notifFollowHint.
  ///
  /// In ar, this message translates to:
  /// **'لم يتابعه أحد بعد. إن تابعته لم يصعد إلى من فوقك.'**
  String get notifFollowHint;

  /// No description provided for @notifFollow.
  ///
  /// In ar, this message translates to:
  /// **'أتابعه'**
  String get notifFollow;

  /// No description provided for @approvalAmountHidden.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ لا يظهر لك'**
  String get approvalAmountHidden;

  /// No description provided for @approvalMasked.
  ///
  /// In ar, this message translates to:
  /// **'حقول في هذا الطلب لا تظهر لك'**
  String get approvalMasked;

  /// No description provided for @loginMustChange.
  ///
  /// In ar, this message translates to:
  /// **'دخلت بكلمة مرور مؤقتة. غيّرها أولاً من Hub على الويب، ثم ادخل هنا بالجديدة.'**
  String get loginMustChange;

  /// No description provided for @loginMust2fa.
  ///
  /// In ar, this message translates to:
  /// **'حسابك صاحب صلاحيات حساسة، والمنشأة تشترط له التحقق بخطوتين. فعّله من Hub على الويب، ثم ادخل هنا.'**
  String get loginMust2fa;

  /// No description provided for @loginOpenWeb.
  ///
  /// In ar, this message translates to:
  /// **'افتح Hub على الويب'**
  String get loginOpenWeb;

  /// No description provided for @mfaRecoveryLeft.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{كان هذا آخر رمز استرداد لديك. أنشئ قائمة جديدة من Hub على الويب قبل خروجك التالي.} =1{بقي لك رمز استرداد واحد. أنشئ قائمة جديدة من Hub على الويب.} =2{بقي لك رمزا استرداد.} few{بقي لك {n} رموز استرداد.} other{بقي لك {n} رمز استرداد.}}'**
  String mfaRecoveryLeft(int n);

  /// No description provided for @sessionsApp.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق {v}'**
  String sessionsApp(String v);

  /// No description provided for @sessionsIp.
  ///
  /// In ar, this message translates to:
  /// **'العنوان {ip}'**
  String sessionsIp(String ip);

  /// No description provided for @sessionsOpened.
  ///
  /// In ar, this message translates to:
  /// **'فُتحت {when}'**
  String sessionsOpened(String when);

  /// No description provided for @sessionsWebNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه هواتفك وحدها. المتصفحات المفتوحة بحسابك تراها من صفحة الأمان في Hub على الويب.'**
  String get sessionsWebNote;

  /// No description provided for @outTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلى أين نتجه'**
  String get outTitle;

  /// No description provided for @outAbout.
  ///
  /// In ar, this message translates to:
  /// **'هل نصل، ومتى يضيق النقد، وماذا نفعل'**
  String get outAbout;

  /// No description provided for @outBasis.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get outBasis;

  /// No description provided for @outReach.
  ///
  /// In ar, this message translates to:
  /// **'هل نصل؟'**
  String get outReach;

  /// No description provided for @outYear.
  ///
  /// In ar, this message translates to:
  /// **'{label}، سنة تبدأ {month}'**
  String outYear(String label, String month);

  /// No description provided for @outYearEnd.
  ///
  /// In ar, this message translates to:
  /// **'نتوقع نهاية السنة'**
  String get outYearEnd;

  /// No description provided for @outYearEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت السنة على'**
  String get outYearEnded;

  /// No description provided for @outBetween.
  ///
  /// In ar, this message translates to:
  /// **'بين {low} و{high}'**
  String outBetween(String low, String high);

  /// No description provided for @outTo.
  ///
  /// In ar, this message translates to:
  /// **'{low} إلى {high}'**
  String outTo(String low, String high);

  /// No description provided for @outNoRange.
  ///
  /// In ar, this message translates to:
  /// **'بلا مدى: المحاولات على هذا البعد {n}، ولا تكفي لقياسه'**
  String outNoRange(int n);

  /// No description provided for @outNoRangePlain.
  ///
  /// In ar, this message translates to:
  /// **'بلا مدى'**
  String get outNoRangePlain;

  /// No description provided for @outNoForecast.
  ///
  /// In ar, this message translates to:
  /// **'لا توقع: {why}'**
  String outNoForecast(String why);

  /// No description provided for @outBudget.
  ///
  /// In ar, this message translates to:
  /// **'الموازنة'**
  String get outBudget;

  /// No description provided for @outSoFar.
  ///
  /// In ar, this message translates to:
  /// **'حتى نهاية {month}'**
  String outSoFar(String month);

  /// No description provided for @outOn.
  ///
  /// In ar, this message translates to:
  /// **'على الموازنة'**
  String get outOn;

  /// No description provided for @outBetter.
  ///
  /// In ar, this message translates to:
  /// **'أفضل منها'**
  String get outBetter;

  /// No description provided for @outWorse.
  ///
  /// In ar, this message translates to:
  /// **'أسوأ منها'**
  String get outWorse;

  /// No description provided for @outLeft.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get outLeft;

  /// No description provided for @outSpent.
  ///
  /// In ar, this message translates to:
  /// **'استُنفدت قبل نهاية السنة'**
  String get outSpent;

  /// No description provided for @outReached.
  ///
  /// In ar, this message translates to:
  /// **'بلغناها قبل نهاية السنة'**
  String get outReached;

  /// No description provided for @outInDays.
  ///
  /// In ar, this message translates to:
  /// **'في {days}'**
  String outInDays(String days);

  /// No description provided for @outPerMonth.
  ///
  /// In ar, this message translates to:
  /// **'في الشهر'**
  String get outPerMonth;

  /// No description provided for @outMonthly.
  ///
  /// In ar, this message translates to:
  /// **'{amount} في الشهر، والباقي {days}'**
  String outMonthly(String amount, String days);

  /// No description provided for @outParts.
  ///
  /// In ar, this message translates to:
  /// **'مم الفرق عن الموازنة'**
  String get outParts;

  /// No description provided for @outPartQty.
  ///
  /// In ar, this message translates to:
  /// **'من الكمية'**
  String get outPartQty;

  /// No description provided for @outPartUnits.
  ///
  /// In ar, this message translates to:
  /// **'{n} قطعة مقابل {planned}'**
  String outPartUnits(String n, String planned);

  /// No description provided for @outPartPrice.
  ///
  /// In ar, this message translates to:
  /// **'من متوسط السعر'**
  String get outPartPrice;

  /// No description provided for @outPartPriceNote.
  ///
  /// In ar, this message translates to:
  /// **'السعر نفسه أو مزيج الأصناف'**
  String get outPartPriceNote;

  /// No description provided for @outPartRest.
  ///
  /// In ar, this message translates to:
  /// **'من السعر ومما بيع بلا قطع'**
  String get outPartRest;

  /// No description provided for @outPartOther.
  ///
  /// In ar, this message translates to:
  /// **'ومنه إيراد بلا قطع، كالتوصيل والخدمات: {amount}. ولا يُفصل عن السعر.'**
  String outPartOther(String amount);

  /// No description provided for @outChartSay.
  ///
  /// In ar, this message translates to:
  /// **'مجموع {label} منذ أول السنة شهراً بشهر.'**
  String outChartSay(String label);

  /// No description provided for @outDone.
  ///
  /// In ar, this message translates to:
  /// **'ما حصل، مجموعاً منذ أول السنة'**
  String get outDone;

  /// No description provided for @outAhead.
  ///
  /// In ar, this message translates to:
  /// **'ما نتوقعه'**
  String get outAhead;

  /// No description provided for @outRangeKey.
  ///
  /// In ar, this message translates to:
  /// **'المدى: يسع 8 من كل 10 أخطاء وقعنا فيها من قبل'**
  String get outRangeKey;

  /// No description provided for @outMonthsTable.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام شهراً بشهر'**
  String get outMonthsTable;

  /// No description provided for @outMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get outMonth;

  /// No description provided for @outActual.
  ///
  /// In ar, this message translates to:
  /// **'ما حصل'**
  String get outActual;

  /// No description provided for @outRangeCol.
  ///
  /// In ar, this message translates to:
  /// **'المدى'**
  String get outRangeCol;

  /// No description provided for @outPartial.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل'**
  String get outPartial;

  /// No description provided for @outUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف'**
  String get outUnknown;

  /// No description provided for @outHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف توقعناه، وكم أخطأنا من قبل'**
  String get outHow;

  /// No description provided for @outTurn.
  ///
  /// In ar, this message translates to:
  /// **'في آخر {n, plural, one{شهر} two{شهرين} few{{n} أشهر} other{{n} شهراً}} ابتعد الواقع عن التوقع {off}، أكثر مما اعتيد، فمُدّ المدى.'**
  String outTurn(int n, String off);

  /// No description provided for @outLeanMore.
  ///
  /// In ar, this message translates to:
  /// **'زاد الواقع على التوقع {n, plural, one{شهراً} two{شهرين متتابعين} few{{n} أشهر متتابعة} other{{n} شهراً متتابعاً}}.'**
  String outLeanMore(int n);

  /// No description provided for @outLeanLess.
  ///
  /// In ar, this message translates to:
  /// **'نقص الواقع عن التوقع {n, plural, one{شهراً} two{شهرين متتابعين} few{{n} أشهر متتابعة} other{{n} شهراً متتابعاً}}.'**
  String outLeanLess(int n);

  /// No description provided for @outSaid.
  ///
  /// In ar, this message translates to:
  /// **'قلنا'**
  String get outSaid;

  /// No description provided for @outWas.
  ///
  /// In ar, this message translates to:
  /// **'وكان'**
  String get outWas;

  /// No description provided for @outCash.
  ///
  /// In ar, this message translates to:
  /// **'متى يضيق النقد؟'**
  String get outCash;

  /// No description provided for @outCashUnknown.
  ///
  /// In ar, this message translates to:
  /// **'النقد القادم'**
  String get outCashUnknown;

  /// No description provided for @outWeeks.
  ///
  /// In ar, this message translates to:
  /// **'13 أسبوعاً بعد {day}'**
  String outWeeks(String day);

  /// No description provided for @outLowest.
  ///
  /// In ar, this message translates to:
  /// **'أدنى نقطة، يوم {day}'**
  String outLowest(String day);

  /// No description provided for @outLowestPoint.
  ///
  /// In ar, this message translates to:
  /// **'أدنى نقطة للنقد'**
  String get outLowestPoint;

  /// No description provided for @outOpening.
  ///
  /// In ar, this message translates to:
  /// **'نقد الدفاتر في {day}'**
  String outOpening(String day);

  /// No description provided for @outAfterWeeks.
  ///
  /// In ar, this message translates to:
  /// **'بعد 13 أسبوعاً'**
  String get outAfterWeeks;

  /// No description provided for @outFloor.
  ///
  /// In ar, this message translates to:
  /// **'الحد'**
  String get outFloor;

  /// No description provided for @outUnset.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب'**
  String get outUnset;

  /// No description provided for @outFloorZero.
  ///
  /// In ar, this message translates to:
  /// **'فالقياس على الصفر'**
  String get outFloorZero;

  /// No description provided for @outRecordedOnly.
  ///
  /// In ar, this message translates to:
  /// **'المرسوم مما هو مسجل وحده، بلا مبيعات قادمة ولا تكلفتها: {why}'**
  String outRecordedOnly(String why);

  /// No description provided for @outCashSay.
  ///
  /// In ar, this message translates to:
  /// **'النقد أسبوعاً بأسبوع فيما مضى، ويوماً بيوم فيما يأتي.'**
  String get outCashSay;

  /// No description provided for @outCashDone.
  ///
  /// In ar, this message translates to:
  /// **'نقد الدفاتر'**
  String get outCashDone;

  /// No description provided for @outRecorded.
  ///
  /// In ar, this message translates to:
  /// **'مما هو مسجل وحده'**
  String get outRecorded;

  /// No description provided for @outCashRange.
  ///
  /// In ar, this message translates to:
  /// **'المدى: تحصيل أسرع أو أبطأ مما اعتدناه، ومبيعات في حدي توقعها'**
  String get outCashRange;

  /// No description provided for @outCashRangeRecorded.
  ///
  /// In ar, this message translates to:
  /// **'المدى: تحصيل أسرع أو أبطأ مما اعتدناه'**
  String get outCashRangeRecorded;

  /// No description provided for @outWeekTable.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد أسبوعاً بأسبوع'**
  String get outWeekTable;

  /// No description provided for @outWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع، حتى'**
  String get outWeek;

  /// No description provided for @outWeekLowest.
  ///
  /// In ar, this message translates to:
  /// **'أدنى يوم فيه'**
  String get outWeekLowest;

  /// No description provided for @outWeekEnd.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع في آخره'**
  String get outWeekEnd;

  /// No description provided for @outWeekEndRecorded.
  ///
  /// In ar, this message translates to:
  /// **'من المسجل وحده في آخره'**
  String get outWeekEndRecorded;

  /// No description provided for @outFlowTable.
  ///
  /// In ar, this message translates to:
  /// **'ما يدخل وما يخرج كل أسبوع'**
  String get outFlowTable;

  /// No description provided for @outExpectedOf.
  ///
  /// In ar, this message translates to:
  /// **'{label} (متوقع)'**
  String outExpectedOf(String label);

  /// No description provided for @outFrom.
  ///
  /// In ar, this message translates to:
  /// **'من أين كل رقم'**
  String get outFrom;

  /// No description provided for @outItems.
  ///
  /// In ar, this message translates to:
  /// **'التزامات في Hub'**
  String get outItems;

  /// No description provided for @outItemPast.
  ///
  /// In ar, this message translates to:
  /// **'مضى موعده، فحُسب في أول يوم'**
  String get outItemPast;

  /// No description provided for @outSame.
  ///
  /// In ar, this message translates to:
  /// **'وصل إلى الدفاتر، فحُسب منها وحدها'**
  String get outSame;

  /// No description provided for @outSameNote.
  ///
  /// In ar, this message translates to:
  /// **'يُعرف بمبلغه وقرب موعده لا باسم المورّد.'**
  String get outSameNote;

  /// No description provided for @outTwice.
  ///
  /// In ar, this message translates to:
  /// **'مكتوب في وحدتين، فحُسب مرة'**
  String get outTwice;

  /// No description provided for @outDo.
  ///
  /// In ar, this message translates to:
  /// **'ماذا أفعل؟'**
  String get outDo;

  /// No description provided for @outDoShort.
  ///
  /// In ar, this message translates to:
  /// **'ينقص {amount} عند أدنى نقطة، يوم {day}'**
  String outDoShort(String amount, String day);

  /// No description provided for @outDoShortNote.
  ///
  /// In ar, this message translates to:
  /// **'على العملاء {later} لا ننتظرها إلا بعد أسبوع الضيق، وللمورّدين {bills} تُدفع قبله أو فيه.'**
  String outDoShortNote(String later, String bills);

  /// No description provided for @outDoStuck.
  ///
  /// In ar, this message translates to:
  /// **'على العملاء {amount} لا نعوّل عليها'**
  String outDoStuck(String amount);

  /// No description provided for @outDoStuckLate.
  ///
  /// In ar, this message translates to:
  /// **'تأخرت أكثر من كل ما سُدد من قبل. افتح أقدمها.'**
  String get outDoStuckLate;

  /// No description provided for @outDoStuckUnmeasured.
  ///
  /// In ar, this message translates to:
  /// **'فات موعدها، ولا تكفي الفواتير المسددة لنعرف متى تُدفع. افتح أقدمها.'**
  String get outDoStuckUnmeasured;

  /// No description provided for @outDoPace.
  ///
  /// In ar, this message translates to:
  /// **'يلزم {amount} {when} لنبلغ الموازنة'**
  String outDoPace(String amount, String when);

  /// No description provided for @outDoPaceExpense.
  ///
  /// In ar, this message translates to:
  /// **'لا يزيد المصروف على {amount} {when} لنبقى ضمن الموازنة'**
  String outDoPaceExpense(String amount, String when);

  /// No description provided for @outDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'والباقي من السنة {days}'**
  String outDaysLeft(String days);

  /// No description provided for @outDoNoFloor.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب حد للنقد'**
  String get outDoNoFloor;

  /// No description provided for @outDoNoFloorNote.
  ///
  /// In ar, this message translates to:
  /// **'يكتبه المالك من Hub على الويب. وإلى أن يُكتب فالقياس على الصفر.'**
  String get outDoNoFloorNote;

  /// No description provided for @outDoGaps.
  ///
  /// In ar, this message translates to:
  /// **'التزامات لا يُعرف مبلغها'**
  String get outDoGaps;

  /// No description provided for @outDoGapsNote.
  ///
  /// In ar, this message translates to:
  /// **'مذكورة تحت رسم النقد. أكملها في سجلاتها فيدخل مبلغها.'**
  String get outDoGapsNote;

  /// No description provided for @outDoNoBudget.
  ///
  /// In ar, this message translates to:
  /// **'لا موازنة معتمدة لهذا الرقم'**
  String get outDoNoBudget;

  /// No description provided for @outDoNoBudgetNote.
  ///
  /// In ar, this message translates to:
  /// **'بلا موازنة نعرف إلى أين نتجه لا هل نصل. تُكتب من Hub على الويب.'**
  String get outDoNoBudgetNote;

  /// No description provided for @outTry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب: ماذا لو؟'**
  String get outTry;

  /// No description provided for @outTryNote.
  ///
  /// In ar, this message translates to:
  /// **'حساب فقط. لا يتغير سجل في Hub ولا في أودو.'**
  String get outTryNote;

  /// No description provided for @outLeverSales.
  ///
  /// In ar, this message translates to:
  /// **'كمية المبيعات (%)'**
  String get outLeverSales;

  /// No description provided for @outLeverPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر (%)'**
  String get outLeverPrice;

  /// No description provided for @outLeverDelay.
  ///
  /// In ar, this message translates to:
  /// **'يتأخر التحصيل (يوم)'**
  String get outLeverDelay;

  /// No description provided for @outLeverExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف جديد ({currency})'**
  String outLeverExpense(String currency);

  /// No description provided for @outLeverOnce.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة، لا كل شهر'**
  String get outLeverOnce;

  /// No description provided for @outTryGo.
  ///
  /// In ar, this message translates to:
  /// **'احسب التجربة'**
  String get outTryGo;

  /// No description provided for @outTryBack.
  ///
  /// In ar, this message translates to:
  /// **'عُد إلى الأصل'**
  String get outTryBack;

  /// No description provided for @outTryFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحسب التجربة: {why}'**
  String outTryFailed(String why);

  /// No description provided for @outIf.
  ///
  /// In ar, this message translates to:
  /// **'لو: {words}'**
  String outIf(String words);

  /// No description provided for @outNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get outNow;

  /// No description provided for @outThen.
  ///
  /// In ar, this message translates to:
  /// **'بعد التجربة'**
  String get outThen;

  /// No description provided for @outYearEndOf.
  ///
  /// In ar, this message translates to:
  /// **'{label} في نهاية السنة'**
  String outYearEndOf(String label);

  /// No description provided for @outFall.
  ///
  /// In ar, this message translates to:
  /// **'ينزل عن الحد'**
  String get outFall;

  /// No description provided for @outFallWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع {n}'**
  String outFallWeek(int n);

  /// No description provided for @outFallMay.
  ///
  /// In ar, this message translates to:
  /// **'قد ينزل في الأسبوع {n}'**
  String outFallMay(int n);

  /// No description provided for @outFallNone.
  ///
  /// In ar, this message translates to:
  /// **'لا ينزل'**
  String get outFallNone;

  /// No description provided for @outOwnCash.
  ///
  /// In ar, this message translates to:
  /// **'تابع تدبير النقد بمهمة'**
  String get outOwnCash;

  /// No description provided for @outOwnBudget.
  ///
  /// In ar, this message translates to:
  /// **'تابع الموازنة بمهمة'**
  String get outOwnBudget;

  /// No description provided for @outProposedCash.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها راصد النقد حين توقع أن ينزل عن الحد. لا تُنشأ حتى تعتمدها.'**
  String get outProposedCash;

  /// No description provided for @outProposedBudget.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها راصد الموازنة حين تجاوزها المصروف أو توقع تجاوزها. لا تُنشأ حتى تعتمدها.'**
  String get outProposedBudget;

  /// No description provided for @outRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الاقتراح، ولا يعود للحال نفسها.'**
  String get outRejected;

  /// No description provided for @outAsOf.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم مكتمل {day}. وما بعده توقع لا قياس.'**
  String outAsOf(String day);

  /// No description provided for @outBooksAsOf.
  ///
  /// In ar, this message translates to:
  /// **'والدفاتر حتى {day}.'**
  String outBooksAsOf(String day);

  /// No description provided for @repTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز التقارير'**
  String get repTitle;

  /// No description provided for @repAbout.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الشركة بسؤالها ورسمها'**
  String get repAbout;

  /// No description provided for @repOne.
  ///
  /// In ar, this message translates to:
  /// **'تقرير'**
  String get repOne;

  /// No description provided for @repAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسأل بكلماتك: من لم يسدد لنا؟'**
  String get repAsk;

  /// No description provided for @repClear.
  ///
  /// In ar, this message translates to:
  /// **'امسح البحث'**
  String get repClear;

  /// No description provided for @repSaved.
  ///
  /// In ar, this message translates to:
  /// **'تقاريري المحفوظة'**
  String get repSaved;

  /// No description provided for @repReceived.
  ///
  /// In ar, this message translates to:
  /// **'يصلني من زملائي'**
  String get repReceived;

  /// No description provided for @repFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {who}'**
  String repFrom(String who);

  /// No description provided for @repNone.
  ///
  /// In ar, this message translates to:
  /// **'لا تقارير تفتح لحسابك.'**
  String get repNone;

  /// No description provided for @repNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا تقرير يجيب هذا السؤال. جرّب كلمات أخرى.'**
  String get repNoMatch;

  /// No description provided for @repClosest.
  ///
  /// In ar, this message translates to:
  /// **'الأقرب إلى سؤالك'**
  String get repClosest;

  /// No description provided for @repOther.
  ///
  /// In ar, this message translates to:
  /// **'تقارير أخرى'**
  String get repOther;

  /// No description provided for @repOnWeb.
  ///
  /// In ar, this message translates to:
  /// **'يُفتح على الويب'**
  String get repOnWeb;

  /// No description provided for @repShut.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد يفتح لحسابك'**
  String get repShut;

  /// No description provided for @repSends.
  ///
  /// In ar, this message translates to:
  /// **'يُرسل {when}'**
  String repSends(String when);

  /// No description provided for @repPaused.
  ///
  /// In ar, this message translates to:
  /// **'إرساله موقوف'**
  String get repPaused;

  /// No description provided for @repLastFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرساله آخر مرة'**
  String get repLastFailed;

  /// No description provided for @repWaiting.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر اكتمال مصدره ثم يُرسل'**
  String get repWaiting;

  /// No description provided for @repOwnerLost.
  ///
  /// In ar, this message translates to:
  /// **'توقف إرساله: لم يعد يفتح لصاحبه'**
  String get repOwnerLost;

  /// No description provided for @repBadPeriod.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة الفترة: {why}. المعروض الشهر حتى أمس.'**
  String repBadPeriod(String why);

  /// No description provided for @repDetail.
  ///
  /// In ar, this message translates to:
  /// **'التفصيل'**
  String get repDetail;

  /// No description provided for @repEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا صفوف في هذه الاختيارات. هذا فراغ مقروء من المصدر.'**
  String get repEmpty;

  /// No description provided for @repSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {name}، مستوردة للقراءة. ولا تُجمع مع سجلات Hub.'**
  String repSource(String name);

  /// No description provided for @repSaveOnWeb.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التقرير وجدولته وتنزيله CSV من Hub على الويب.'**
  String get repSaveOnWeb;

  /// No description provided for @repOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح شاشته'**
  String get repOpen;

  /// No description provided for @repOpenWeb.
  ///
  /// In ar, this message translates to:
  /// **'افتح شاشته على الويب'**
  String get repOpenWeb;

  /// No description provided for @repMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر حتى أمس'**
  String get repMonth;

  /// No description provided for @repLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الماضي كاملاً'**
  String get repLastMonth;

  /// No description provided for @repDays30.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يوماً'**
  String get repDays30;

  /// No description provided for @repQuarter.
  ///
  /// In ar, this message translates to:
  /// **'هذا الربع حتى أمس'**
  String get repQuarter;

  /// No description provided for @repYear.
  ///
  /// In ar, this message translates to:
  /// **'هذه السنة حتى أمس'**
  String get repYear;

  /// No description provided for @repCustom.
  ///
  /// In ar, this message translates to:
  /// **'فترة أحددها'**
  String get repCustom;

  /// No description provided for @repPrevious.
  ///
  /// In ar, this message translates to:
  /// **'الفترة السابقة'**
  String get repPrevious;

  /// No description provided for @repLastYear.
  ///
  /// In ar, this message translates to:
  /// **'نفس الفترة من العام الماضي'**
  String get repLastYear;

  /// No description provided for @repBy.
  ///
  /// In ar, this message translates to:
  /// **'بحسب'**
  String get repBy;

  /// No description provided for @repByProduct.
  ///
  /// In ar, this message translates to:
  /// **'المنتج'**
  String get repByProduct;

  /// No description provided for @repByChannel.
  ///
  /// In ar, this message translates to:
  /// **'القناة'**
  String get repByChannel;

  /// No description provided for @repByCustomer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get repByCustomer;

  /// No description provided for @repState.
  ///
  /// In ar, this message translates to:
  /// **'الحال'**
  String get repState;

  /// No description provided for @repNeeds.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج قراراً'**
  String get repNeeds;

  /// No description provided for @repOut.
  ///
  /// In ar, this message translates to:
  /// **'نفد'**
  String get repOut;

  /// No description provided for @repShort.
  ///
  /// In ar, this message translates to:
  /// **'ينفد قبل وصول التوريد'**
  String get repShort;

  /// No description provided for @repReorder.
  ///
  /// In ar, this message translates to:
  /// **'حان طلبه'**
  String get repReorder;

  /// No description provided for @repEnough.
  ///
  /// In ar, this message translates to:
  /// **'يكفي'**
  String get repEnough;

  /// No description provided for @repIdle.
  ///
  /// In ar, this message translates to:
  /// **'لا بيع حديثاً'**
  String get repIdle;

  /// No description provided for @repStateUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معلوم'**
  String get repStateUnknown;

  /// No description provided for @repAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الأصناف'**
  String get repAll;

  /// No description provided for @repNoCompare.
  ///
  /// In ar, this message translates to:
  /// **'بلا مقارنة: {why}'**
  String repNoCompare(String why);

  /// No description provided for @repUp.
  ///
  /// In ar, this message translates to:
  /// **'زاد'**
  String get repUp;

  /// No description provided for @repDown.
  ///
  /// In ar, this message translates to:
  /// **'نقص'**
  String get repDown;

  /// No description provided for @repFlat.
  ///
  /// In ar, this message translates to:
  /// **'لم يتغير'**
  String get repFlat;

  /// No description provided for @repWas.
  ///
  /// In ar, this message translates to:
  /// **'وكان {amount}'**
  String repWas(String amount);

  /// No description provided for @repIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'مصدر هذه الفترة لم يصل كاملاً بعد، فلا تعتمد الرقم نهائياً.'**
  String get repIncomplete;

  /// No description provided for @repTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع {amount}.'**
  String repTotal(String amount);

  /// No description provided for @repIn.
  ///
  /// In ar, this message translates to:
  /// **'المبالغ بـ{currency}.'**
  String repIn(String currency);

  /// No description provided for @repUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معلوم'**
  String get repUnknown;

  /// No description provided for @repParts.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء جدولاً'**
  String get repParts;

  /// No description provided for @repCameFrom.
  ///
  /// In ar, this message translates to:
  /// **'من أين جاء'**
  String get repCameFrom;

  /// No description provided for @repWentTo.
  ///
  /// In ar, this message translates to:
  /// **'أين ذهب'**
  String get repWentTo;

  /// No description provided for @repMain.
  ///
  /// In ar, this message translates to:
  /// **'الرقم بجانب كل سطر: {column}'**
  String repMain(String column);

  /// No description provided for @repSavedFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة تقاريرك المحفوظة الآن. اسحب للتحديث.'**
  String get repSavedFailed;

  /// No description provided for @wfDraftWait.
  ///
  /// In ar, this message translates to:
  /// **'تنتظر من يعتمدها، ولا يُعمل بها قبل ذلك.'**
  String get wfDraftWait;

  /// No description provided for @wfApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد الشروط'**
  String get wfApprove;

  /// No description provided for @wfApproveAsk.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد النسخة {n}؟'**
  String wfApproveAsk(int n);

  /// No description provided for @wfApproveBody.
  ///
  /// In ar, this message translates to:
  /// **'يعمل بها «{name}» من الآن بدل ما قبلها.'**
  String wfApproveBody(String name);

  /// No description provided for @wfApproved.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمدت الشروط'**
  String get wfApproved;

  /// No description provided for @wfRefuse.
  ///
  /// In ar, this message translates to:
  /// **'رفض الشروط'**
  String get wfRefuse;

  /// No description provided for @wfRefuseWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get wfRefuseWhy;

  /// No description provided for @wfRefuseDo.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get wfRefuseDo;

  /// No description provided for @wfRefused.
  ///
  /// In ar, this message translates to:
  /// **'رُفضت الشروط'**
  String get wfRefused;

  /// No description provided for @wfTermsWho.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول عنه'**
  String get wfTermsWho;

  /// No description provided for @wfGive.
  ///
  /// In ar, this message translates to:
  /// **'أسند إليه عملاً'**
  String get wfGive;

  /// No description provided for @wfGiveDo.
  ///
  /// In ar, this message translates to:
  /// **'إسناد'**
  String get wfGiveDo;

  /// No description provided for @wfGiven.
  ///
  /// In ar, this message translates to:
  /// **'أُسند العمل'**
  String get wfGiven;

  /// No description provided for @wfGiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب'**
  String get wfGiveTitle;

  /// No description provided for @wfGiveWhat.
  ///
  /// In ar, this message translates to:
  /// **'التفصيل'**
  String get wfGiveWhat;

  /// No description provided for @wfGiveDue.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get wfGiveDue;

  /// No description provided for @wfGiveProject.
  ///
  /// In ar, this message translates to:
  /// **'المشروع'**
  String get wfGiveProject;

  /// No description provided for @wfGiveProjectMaybe.
  ///
  /// In ar, this message translates to:
  /// **'المشروع، إن وُجد'**
  String get wfGiveProjectMaybe;

  /// No description provided for @wfGiveNoProjects.
  ///
  /// In ar, this message translates to:
  /// **'لا مشروع في شركته تراه، والإسناد يحتاج واحداً.'**
  String get wfGiveNoProjects;

  /// No description provided for @wfHand.
  ///
  /// In ar, this message translates to:
  /// **'أسندها إلى موظف رقمي'**
  String get wfHand;

  /// No description provided for @wfTake.
  ///
  /// In ar, this message translates to:
  /// **'اسحبها منه'**
  String get wfTake;

  /// No description provided for @wfTakeAsk.
  ///
  /// In ar, this message translates to:
  /// **'سحب المهمة من الموظف الرقمي؟'**
  String get wfTakeAsk;

  /// No description provided for @wfTakeBody.
  ///
  /// In ar, this message translates to:
  /// **'تعود المهمة بلا مسؤول، وتنتهي جولته المفتوحة.'**
  String get wfTakeBody;

  /// No description provided for @wfTaken.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت المهمة'**
  String get wfTaken;

  /// No description provided for @wfAgain.
  ///
  /// In ar, this message translates to:
  /// **'أعد تشغيلها'**
  String get wfAgain;

  /// No description provided for @wfAgainDone.
  ///
  /// In ar, this message translates to:
  /// **'عادت إلى الصف'**
  String get wfAgainDone;

  /// No description provided for @wfDigitalHidden.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول هذه المهمة محجوب عن دورك، فلا يُقال من يعملها.'**
  String get wfDigitalHidden;

  /// No description provided for @wfFollowAsk.
  ///
  /// In ar, this message translates to:
  /// **'فتح مهمة بهذه المتابعة؟'**
  String get wfFollowAsk;

  /// No description provided for @wfFollowDo.
  ///
  /// In ar, this message translates to:
  /// **'افتح مهمتها'**
  String get wfFollowDo;

  /// No description provided for @wfFollowDone.
  ///
  /// In ar, this message translates to:
  /// **'فُتحت المهمة باسمك'**
  String get wfFollowDone;

  /// No description provided for @wfFollowNo.
  ///
  /// In ar, this message translates to:
  /// **'رفض المتابعة'**
  String get wfFollowNo;

  /// No description provided for @wfFollowNoDone.
  ///
  /// In ar, this message translates to:
  /// **'رُفضت المتابعة'**
  String get wfFollowNoDone;

  /// No description provided for @kpiRuleFirst.
  ///
  /// In ar, this message translates to:
  /// **'لم تتغير قاعدته منذ بُني المؤشر'**
  String get kpiRuleFirst;

  /// No description provided for @kpiRule.
  ///
  /// In ar, this message translates to:
  /// **'القاعدة رقم {n}، منذ {day}'**
  String kpiRule(int n, String day);

  /// No description provided for @kpiSourceShut.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {name}، ولا يفتح لحسابك'**
  String kpiSourceShut(String name);

  /// No description provided for @planEndedWhy.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {why}'**
  String planEndedWhy(String why);

  /// No description provided for @planDecisionGone.
  ///
  /// In ar, this message translates to:
  /// **'حُذف القرار الذي سُجل لهذه المراجعة.'**
  String get planDecisionGone;

  /// No description provided for @planDecisionHidden.
  ///
  /// In ar, this message translates to:
  /// **'لهذه المراجعة قرار لا يظهر لحسابك.'**
  String get planDecisionHidden;

  /// No description provided for @planDecisionNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجل قرار لهذه المراجعة.'**
  String get planDecisionNone;

  /// No description provided for @planVersions.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الخطة'**
  String get planVersions;

  /// No description provided for @planVersionDraft.
  ///
  /// In ar, this message translates to:
  /// **'ما فيها يُقرأ في هذه الصفحة حتى تُعتمد.'**
  String get planVersionDraft;

  /// No description provided for @planBecause.
  ///
  /// In ar, this message translates to:
  /// **'لأن: {why}'**
  String planBecause(String why);

  /// No description provided for @planCancelledWhy.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت: {why}'**
  String planCancelledWhy(String why);

  /// No description provided for @planDecidedOn.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمدت {day}'**
  String planDecidedOn(String day);

  /// No description provided for @planChangedFrom.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي تغير عن النسخة {n}'**
  String planChangedFrom(int n);

  /// No description provided for @planTradeOff.
  ///
  /// In ar, this message translates to:
  /// **'ما نتركه لأجلها'**
  String get planTradeOff;

  /// No description provided for @planDifference.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي تغير'**
  String get planDifference;

  /// No description provided for @planBetween.
  ///
  /// In ar, this message translates to:
  /// **'من النسخة {a} إلى النسخة {b}'**
  String planBetween(int a, int b);

  /// No description provided for @planWhyChanged.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تغيرت'**
  String get planWhyChanged;

  /// No description provided for @planEased.
  ///
  /// In ar, this message translates to:
  /// **'ما صار أسهل'**
  String get planEased;

  /// No description provided for @planEveryChange.
  ///
  /// In ar, this message translates to:
  /// **'كل ما تغير'**
  String get planEveryChange;

  /// No description provided for @planSame.
  ///
  /// In ar, this message translates to:
  /// **'لا فرق بين النسختين فيما تراه.'**
  String get planSame;

  /// No description provided for @planWasValue.
  ///
  /// In ar, this message translates to:
  /// **'كان: {v}'**
  String planWasValue(String v);

  /// No description provided for @planNowValue.
  ///
  /// In ar, this message translates to:
  /// **'صار: {v}'**
  String planNowValue(String v);

  /// No description provided for @dutyOwnerHidden.
  ///
  /// In ar, this message translates to:
  /// **'المسؤول: لا يظهر لك'**
  String get dutyOwnerHidden;

  /// No description provided for @dutyOwnerNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا مسؤول'**
  String get dutyOwnerNone;

  /// No description provided for @dutyTabProcedures.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات'**
  String get dutyTabProcedures;

  /// No description provided for @dutyWebCalendar.
  ///
  /// In ar, this message translates to:
  /// **'كتابة الإجراءات واعتمادها، والتقويم، في Hub على الويب.'**
  String get dutyWebCalendar;

  /// No description provided for @dutyWeekUnsure.
  ///
  /// In ar, this message translates to:
  /// **'لا متأخر فيما يظهر لك، وبعض المواعيد محجوب عنك فقد يكون فيه ما تأخر.'**
  String get dutyWeekUnsure;

  /// No description provided for @dutyAskOther.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب ممن يملكه: {act}'**
  String dutyAskOther(String act);

  /// No description provided for @riskUnproven.
  ///
  /// In ar, this message translates to:
  /// **'أُغلقت بلا دليل قائم'**
  String get riskUnproven;

  /// No description provided for @riskUnprovenNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يثبت شيء أنها زالت. أسند دليلها أو أعد فتحها.'**
  String get riskUnprovenNote;

  /// No description provided for @riskScoreHidden.
  ///
  /// In ar, this message translates to:
  /// **'درجته لا تظهر لك'**
  String get riskScoreHidden;

  /// No description provided for @riskClosed.
  ///
  /// In ar, this message translates to:
  /// **'خطر مغلق'**
  String get riskClosed;

  /// No description provided for @shownOf.
  ///
  /// In ar, this message translates to:
  /// **'يظهر {n} من {total}.'**
  String shownOf(int n, int total);

  /// No description provided for @procNone.
  ///
  /// In ar, this message translates to:
  /// **'لا إجراءات عمل مكتوبة لهذه الشركة.'**
  String get procNone;

  /// No description provided for @procApproved.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمدت {day}'**
  String procApproved(String day);

  /// No description provided for @procWaiting.
  ///
  /// In ar, this message translates to:
  /// **'نسخة تنتظر الاعتماد'**
  String get procWaiting;

  /// No description provided for @procDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة لم تُرسل'**
  String get procDraft;

  /// No description provided for @procAck.
  ///
  /// In ar, this message translates to:
  /// **'يُقر الموظفون بقراءته'**
  String get procAck;

  /// No description provided for @procUnapproved.
  ///
  /// In ar, this message translates to:
  /// **'بلا نسخة معتمدة'**
  String get procUnapproved;

  /// No description provided for @procClaimed.
  ///
  /// In ar, this message translates to:
  /// **'مكتوب «سارية» ولم تُعتمد له نسخة.'**
  String get procClaimed;

  /// No description provided for @proofLink.
  ///
  /// In ar, this message translates to:
  /// **'اربط سجلاً دليلاً'**
  String get proofLink;

  /// No description provided for @proofLinkFrom.
  ///
  /// In ar, this message translates to:
  /// **'من أي سجلات'**
  String get proofLinkFrom;

  /// No description provided for @proofLinkMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر السجل أولاً'**
  String get proofLinkMissing;

  /// No description provided for @proofLinkDates.
  ///
  /// In ar, this message translates to:
  /// **'السجل يُحكم عليه بتاريخه المسجل. اكتب التاريخ هنا إن لم يكن له تاريخ.'**
  String get proofLinkDates;

  /// No description provided for @proofSeen.
  ///
  /// In ar, this message translates to:
  /// **'تاريخه'**
  String get proofSeen;

  /// No description provided for @proofLinkSend.
  ///
  /// In ar, this message translates to:
  /// **'اربط السجل'**
  String get proofLinkSend;

  /// No description provided for @proofLinked.
  ///
  /// In ar, this message translates to:
  /// **'رُبط السجل دليلاً'**
  String get proofLinked;

  /// No description provided for @proofOpenFile.
  ///
  /// In ar, this message translates to:
  /// **'افتح الملف'**
  String get proofOpenFile;

  /// No description provided for @proofWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'اسحب الدليل'**
  String get proofWithdraw;

  /// No description provided for @proofWithdrawFile.
  ///
  /// In ar, this message translates to:
  /// **'يبقى الملف في مرفقات السجل، ولا يُحتسب دليلاً بعدها.'**
  String get proofWithdrawFile;

  /// No description provided for @proofWithdrawBody.
  ///
  /// In ar, this message translates to:
  /// **'يبقى السجل المربوط كما هو، ولا يُحتسب دليلاً بعدها.'**
  String get proofWithdrawBody;

  /// No description provided for @proofWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سُحب الدليل'**
  String get proofWithdrawn;

  /// No description provided for @contDepHidden.
  ///
  /// In ar, this message translates to:
  /// **'زمن تعافيها لا يظهر لك'**
  String get contDepHidden;

  /// No description provided for @payBankMasked.
  ///
  /// In ar, this message translates to:
  /// **'حساب المستند محجوب عنك. إن كان له حساب سُجلت الدفعة عليه ما لم تختر غيره.'**
  String get payBankMasked;

  /// No description provided for @payBankMaybe.
  ///
  /// In ar, this message translates to:
  /// **'حساب المستند إن كان له'**
  String get payBankMaybe;

  /// No description provided for @notifOnWeb.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة في Hub على الويب.'**
  String get notifOnWeb;

  /// No description provided for @notifChannels.
  ///
  /// In ar, this message translates to:
  /// **'أين يصلك كل نوع'**
  String get notifChannels;

  /// No description provided for @notifChannelsHint.
  ///
  /// In ar, this message translates to:
  /// **'الجرس في Hub يصله كل شيء. وهذه قنوات فوقه.'**
  String get notifChannelsHint;

  /// No description provided for @notifLocked.
  ///
  /// In ar, this message translates to:
  /// **'{names}: لا يُطفأ لهذا النوع.'**
  String notifLocked(String names);

  /// No description provided for @notifQuiet.
  ///
  /// In ar, this message translates to:
  /// **'ساعات الهدوء من {from} إلى {to} بتوقيت المنشأة: يتأجل الدفع إلى نهايتها، والحرج يصل في وقته.'**
  String notifQuiet(String from, String to);

  /// No description provided for @readsTitle.
  ///
  /// In ar, this message translates to:
  /// **'من قرأ السجل'**
  String get readsTitle;

  /// No description provided for @readsSince.
  ///
  /// In ar, this message translates to:
  /// **'بدأ التسجيل {day}.'**
  String readsSince(String day);

  /// No description provided for @readsStopped.
  ///
  /// In ar, this message translates to:
  /// **'وتوقف {day}.'**
  String readsStopped(String day);

  /// No description provided for @readsOff.
  ///
  /// In ar, this message translates to:
  /// **'والتسجيل متوقف الآن.'**
  String get readsOff;

  /// No description provided for @readsKeep.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{يُحفظ يوماً واحداً.} two{يُحفظ يومين.} few{يُحفظ {n} أيام.} many{يُحفظ {n} يوماً.} other{يُحفظ {n} يوم.}}'**
  String readsKeep(int n);

  /// No description provided for @readsNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجل له قراءة قبل قراءتك هذه.'**
  String get readsNone;

  /// No description provided for @readsGone.
  ///
  /// In ar, this message translates to:
  /// **'حساب محذوف'**
  String get readsGone;

  /// No description provided for @readsSaw.
  ///
  /// In ar, this message translates to:
  /// **'عُرض له: {names}'**
  String readsSaw(String names);

  /// No description provided for @readsMore.
  ///
  /// In ar, this message translates to:
  /// **'هذه أحدث القراءات، وقبلها غيرها في Hub على الويب.'**
  String get readsMore;

  /// No description provided for @recordKept.
  ///
  /// In ar, this message translates to:
  /// **'بقي على حاله'**
  String get recordKept;

  /// No description provided for @recordKeptHint.
  ///
  /// In ar, this message translates to:
  /// **'استُعيدت النسخة، إلا هذه الحقول.'**
  String get recordKeptHint;

  /// No description provided for @recordKeptAll.
  ///
  /// In ar, this message translates to:
  /// **'لم يتغير شيء: هذه الحقول لا تُستعاد من النسخة.'**
  String get recordKeptAll;

  /// No description provided for @approvalMineFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل «طلباتي».'**
  String get approvalMineFailed;

  /// No description provided for @listJoin.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listJoin;

  /// No description provided for @approvalTakeBackMin.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أحرف على الأقل'**
  String get approvalTakeBackMin;

  /// No description provided for @errIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'وصل رد الخادم ناقصاً، فلا يُعرض منه شيء.'**
  String get errIncomplete;

  /// No description provided for @srcTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصادر ومطابقتها'**
  String get srcTitle;

  /// No description provided for @srcAbout.
  ///
  /// In ar, this message translates to:
  /// **'هل اكتمل ما استوردناه، وهل يطابق أودو'**
  String get srcAbout;

  /// No description provided for @srcNone.
  ///
  /// In ar, this message translates to:
  /// **'لا مصدر مربوطاً يُعرض حاله.'**
  String get srcNone;

  /// No description provided for @srcSince.
  ///
  /// In ar, this message translates to:
  /// **'البيانات من {day}'**
  String srcSince(String day);

  /// No description provided for @srcNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get srcNow;

  /// No description provided for @srcMonths.
  ///
  /// In ar, this message translates to:
  /// **'شهراً شهراً'**
  String get srcMonths;

  /// No description provided for @srcNotCompared.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقارن بأودو بعد.'**
  String get srcNotCompared;

  /// No description provided for @srcDiffers.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{مقارنة واحدة لا تطابق} =2{مقارنتان لا تطابقان} few{{n} مقارنات لا تطابق} other{{n} مقارنة لا تطابق}}'**
  String srcDiffers(int n);

  /// No description provided for @srcMoved.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{واحدة تغيّرت أثناء المقارنة} =2{اثنتان تغيّرتا أثناء المقارنة} other{{n} تغيّرت أثناء المقارنة}}'**
  String srcMoved(int n);

  /// No description provided for @srcFailed.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{واحدة تعذّرت} =2{اثنتان تعذّرتا} other{{n} تعذّرت}}'**
  String srcFailed(int n);

  /// No description provided for @srcAgrees.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{واحدة تطابق} =2{اثنتان تطابقان} other{{n} تطابق}}'**
  String srcAgrees(int n);

  /// No description provided for @srcAt.
  ///
  /// In ar, this message translates to:
  /// **'قورن {at}'**
  String srcAt(String at);

  /// No description provided for @srcFigure.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get srcFigure;

  /// No description provided for @srcTheirs.
  ///
  /// In ar, this message translates to:
  /// **'في أودو'**
  String get srcTheirs;

  /// No description provided for @srcOurs.
  ///
  /// In ar, this message translates to:
  /// **'عندنا'**
  String get srcOurs;

  /// No description provided for @srcDiff.
  ///
  /// In ar, this message translates to:
  /// **'الفرق'**
  String get srcDiff;

  /// No description provided for @rateTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسعار الصرف'**
  String get rateTitle;

  /// No description provided for @rateAbout.
  ///
  /// In ar, this message translates to:
  /// **'آخر سعر مسجل لكل عملة ومن نشره'**
  String get rateAbout;

  /// No description provided for @rateOn.
  ///
  /// In ar, this message translates to:
  /// **'سعر {day}'**
  String rateOn(String day);

  /// No description provided for @rateNone.
  ///
  /// In ar, this message translates to:
  /// **'لا سعر مسجلاً حتى هذا اليوم.'**
  String get rateNone;

  /// No description provided for @rateWhere.
  ///
  /// In ar, this message translates to:
  /// **'الأسعار تُكتب من Hub على الويب.'**
  String get rateWhere;

  /// No description provided for @rateSays.
  ///
  /// In ar, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String rateSays(String from, String rate, String to);

  /// No description provided for @rateNoSource.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب من نشره'**
  String get rateNoSource;

  /// No description provided for @rateInverted.
  ///
  /// In ar, this message translates to:
  /// **'محسوب من السعر المعكوس'**
  String get rateInverted;

  /// No description provided for @rateOld.
  ///
  /// In ar, this message translates to:
  /// **'مضى عليه أكثر من 31 يوماً، فلا تُحوَّل به المبيعات ولا الدفاتر.'**
  String get rateOld;

  /// No description provided for @closeTitle.
  ///
  /// In ar, this message translates to:
  /// **'إقفال الفترات'**
  String get closeTitle;

  /// No description provided for @closeAbout.
  ///
  /// In ar, this message translates to:
  /// **'حتى متى أُقفلت الدفاتر، ومن طلب ومن اعتمد'**
  String get closeAbout;

  /// No description provided for @closeOpen.
  ///
  /// In ar, this message translates to:
  /// **'لا فترة مقفلة'**
  String get closeOpen;

  /// No description provided for @closeThrough.
  ///
  /// In ar, this message translates to:
  /// **'الدفاتر مقفلة حتى {day}'**
  String closeThrough(String day);

  /// No description provided for @closeMeans.
  ///
  /// In ar, this message translates to:
  /// **'ما كان تاريخه في فترة مقفلة لا يُكتب ولا يُعدَّل ولا يُحذف.'**
  String get closeMeans;

  /// No description provided for @closeAsk.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الإقفال'**
  String get closeAsk;

  /// No description provided for @closeDay.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم يُقفل'**
  String get closeDay;

  /// No description provided for @closeAskThrough.
  ///
  /// In ar, this message translates to:
  /// **'إقفال الدفاتر حتى {day}'**
  String closeAskThrough(String day);

  /// No description provided for @closeNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختيارية)'**
  String get closeNote;

  /// No description provided for @closeAsked.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الطلب، ويعتمده غيرك.'**
  String get closeAsked;

  /// No description provided for @closeWaiting.
  ///
  /// In ar, this message translates to:
  /// **'طلب ينتظر القرار'**
  String get closeWaiting;

  /// No description provided for @closeEntries.
  ///
  /// In ar, this message translates to:
  /// **'القيود في هذه الفترة'**
  String get closeEntries;

  /// No description provided for @closeDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المستندات في هذه الفترة'**
  String get closeDocuments;

  /// No description provided for @closeBlocked.
  ///
  /// In ar, this message translates to:
  /// **'في الفترة مسودات تمنع الإقفال. القيود: {entries}، المستندات: {documents}.'**
  String closeBlocked(int entries, int documents);

  /// No description provided for @closeApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد الإقفال'**
  String get closeApprove;

  /// No description provided for @closeApproveThrough.
  ///
  /// In ar, this message translates to:
  /// **'تُقفل الدفاتر حتى {day}؟'**
  String closeApproveThrough(String day);

  /// No description provided for @closeApproved.
  ///
  /// In ar, this message translates to:
  /// **'أُقفلت الفترة.'**
  String get closeApproved;

  /// No description provided for @closeRefuse.
  ///
  /// In ar, this message translates to:
  /// **'ارفض الطلب'**
  String get closeRefuse;

  /// No description provided for @closeRefused.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الطلب.'**
  String get closeRefused;

  /// No description provided for @closeWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'اسحب طلبي'**
  String get closeWithdraw;

  /// No description provided for @closeWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سُحب الطلب.'**
  String get closeWithdrawn;

  /// No description provided for @closeReopen.
  ///
  /// In ar, this message translates to:
  /// **'أعد فتح الفترة'**
  String get closeReopen;

  /// No description provided for @closeReopenThrough.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح ما أُقفل حتى {day}'**
  String closeReopenThrough(String day);

  /// No description provided for @closeReopened.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد فتح الفترة.'**
  String get closeReopened;

  /// No description provided for @closeHistory.
  ///
  /// In ar, this message translates to:
  /// **'ما سبق'**
  String get closeHistory;

  /// No description provided for @closeBy.
  ///
  /// In ar, this message translates to:
  /// **'الطلب'**
  String get closeBy;

  /// No description provided for @closeDecided.
  ///
  /// In ar, this message translates to:
  /// **'القرار'**
  String get closeDecided;

  /// No description provided for @closeOpened.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الفتح'**
  String get closeOpened;

  /// No description provided for @kindTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصنيف الحسابات'**
  String get kindTitle;

  /// No description provided for @kindAbout.
  ///
  /// In ar, this message translates to:
  /// **'نوع كل مصروف وإيراد، وما لم يُصنَّف بعد'**
  String get kindAbout;

  /// No description provided for @kindNoList.
  ///
  /// In ar, this message translates to:
  /// **'تصنيف الحسابات غير متاح الآن'**
  String get kindNoList;

  /// No description provided for @kindAllDone.
  ///
  /// In ar, this message translates to:
  /// **'كل الحسابات مصنّفة'**
  String get kindAllDone;

  /// No description provided for @kindWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{حساب واحد ينتظر تصنيفه} =2{حسابان ينتظران تصنيفهما} few{{n} حسابات تنتظر تصنيفها} many{{n} حساباً ينتظر تصنيفه} other{{n} حساب ينتظر تصنيفه}}'**
  String kindWaiting(int n);

  /// No description provided for @kindPeriod.
  ///
  /// In ar, this message translates to:
  /// **'المبالغ من {from} إلى {to}'**
  String kindPeriod(String from, String to);

  /// No description provided for @kindReadOnly.
  ///
  /// In ar, this message translates to:
  /// **'يصنّفها من يحرّر القيود.'**
  String get kindReadOnly;

  /// No description provided for @kindEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حساب تحرّك في هذه الفترة.'**
  String get kindEmpty;

  /// No description provided for @kindNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا تصنيف'**
  String get kindNone;

  /// No description provided for @kindStated.
  ///
  /// In ar, this message translates to:
  /// **'من نوع الحساب في أودو'**
  String get kindStated;

  /// No description provided for @kindMaybe.
  ///
  /// In ar, this message translates to:
  /// **'قد يكون: {kind}. {why}'**
  String kindMaybe(String kind, String why);

  /// No description provided for @kindSuggested.
  ///
  /// In ar, this message translates to:
  /// **'{kind} (مقترح)'**
  String kindSuggested(String kind);

  /// No description provided for @kindSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ التصنيف'**
  String get kindSave;

  /// No description provided for @kindSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ التصنيف.'**
  String get kindSaved;

  /// No description provided for @chgTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما تغيّر'**
  String get chgTitle;

  /// No description provided for @chgAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما تغيّر في الشركة ويستحق نظرة، بأرقامه'**
  String get chgAbout;

  /// No description provided for @chgOne.
  ///
  /// In ar, this message translates to:
  /// **'تفصيل الملاحظة'**
  String get chgOne;

  /// No description provided for @chgNothing.
  ///
  /// In ar, this message translates to:
  /// **'نُظر فيه، ولا شيء يستحق الملاحظة.'**
  String get chgNothing;

  /// No description provided for @chgNotJudged.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحكم فيه بعد.'**
  String get chgNotJudged;

  /// No description provided for @chgOwnTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة للمراجعة'**
  String get chgOwnTask;

  /// No description provided for @chgProposed.
  ///
  /// In ar, this message translates to:
  /// **'اقترحها النظام مما لوحظ. لا تُفتح مهمة حتى تعتمدها.'**
  String get chgProposed;

  /// No description provided for @chgRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الاقتراح.'**
  String get chgRejected;

  /// No description provided for @chgPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة والموازنة'**
  String get chgPlan;

  /// No description provided for @chgLimit.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة كبيرة إذا بلغت {amount}. الحد يكتبه المالك من الويب.'**
  String chgLimit(String amount);

  /// No description provided for @chgHidden.
  ///
  /// In ar, this message translates to:
  /// **'محجوب عنك: {what}'**
  String chgHidden(String what);

  /// No description provided for @chgAgainst.
  ///
  /// In ar, this message translates to:
  /// **'مقابل: {span}'**
  String chgAgainst(String span);

  /// No description provided for @chgSince.
  ///
  /// In ar, this message translates to:
  /// **'نُبّه إليها {day}'**
  String chgSince(String day);

  /// No description provided for @chgSeenBy.
  ///
  /// In ar, this message translates to:
  /// **'يتابعها {who} منذ {day}'**
  String chgSeenBy(String who, String day);

  /// No description provided for @chgOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح ما خلفها'**
  String get chgOpen;

  /// No description provided for @chgGone.
  ///
  /// In ar, this message translates to:
  /// **'زالت هذه الملاحظة: لم تعد تنطبق عليها القاعدة.'**
  String get chgGone;

  /// No description provided for @chgRule.
  ///
  /// In ar, this message translates to:
  /// **'القاعدة'**
  String get chgRule;

  /// No description provided for @chgBehind.
  ///
  /// In ar, this message translates to:
  /// **'البنود خلفها'**
  String get chgBehind;

  /// No description provided for @chgPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة {price}'**
  String chgPrice(String price);

  /// No description provided for @auditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تدقيق الدفاتر'**
  String get auditTitle;

  /// No description provided for @auditAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما لا يتفق في السجل المستورد، والقرار فيه'**
  String get auditAbout;

  /// No description provided for @auditPartyHidden.
  ///
  /// In ar, this message translates to:
  /// **'الطرف محجوب عنك'**
  String get auditPartyHidden;

  /// No description provided for @auditNoNames.
  ///
  /// In ar, this message translates to:
  /// **'أسماء الأطراف محجوبة عنك.'**
  String get auditNoNames;

  /// No description provided for @auditOnly.
  ///
  /// In ar, this message translates to:
  /// **'فحص واحد: {check}'**
  String auditOnly(String check);

  /// No description provided for @auditNone.
  ///
  /// In ar, this message translates to:
  /// **'فُحص كل شيء، ولا ملاحظة تنتظر.'**
  String get auditNone;

  /// No description provided for @auditNoneSome.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظة تنتظر فيما فُحص. وما لم يُفحص مذكور تحت.'**
  String get auditNoneSome;

  /// No description provided for @auditNoneHere.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء هنا.'**
  String get auditNoneHere;

  /// No description provided for @auditPending.
  ///
  /// In ar, this message translates to:
  /// **'لم ينته الفحص بعد.'**
  String get auditPending;

  /// No description provided for @auditChecks.
  ///
  /// In ar, this message translates to:
  /// **'الفحوص'**
  String get auditChecks;

  /// No description provided for @auditHidden.
  ///
  /// In ar, this message translates to:
  /// **'فحوص محجوبة عنك مع رصيد البنوك: {what}'**
  String auditHidden(String what);

  /// No description provided for @auditFound.
  ///
  /// In ar, this message translates to:
  /// **'فيه ملاحظات'**
  String get auditFound;

  /// No description provided for @auditClean.
  ///
  /// In ar, this message translates to:
  /// **'سليم'**
  String get auditClean;

  /// No description provided for @auditNotChecked.
  ///
  /// In ar, this message translates to:
  /// **'لم يُفحص'**
  String get auditNotChecked;

  /// No description provided for @auditWaits.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر الفحص'**
  String get auditWaits;

  /// No description provided for @auditCheckMore.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة الفحص وسنواته'**
  String get auditCheckMore;

  /// No description provided for @auditUnsure.
  ///
  /// In ar, this message translates to:
  /// **'قرينة لا حكم: قد يكون صحيحاً.'**
  String get auditUnsure;

  /// No description provided for @auditYearFound.
  ///
  /// In ar, this message translates to:
  /// **'{found} من {of} فيها ملاحظة'**
  String auditYearFound(int found, int of);

  /// No description provided for @auditYearClean.
  ///
  /// In ar, this message translates to:
  /// **'{of} فُحصت، ولا ملاحظة'**
  String auditYearClean(int of);

  /// No description provided for @auditShow.
  ///
  /// In ar, this message translates to:
  /// **'اعرض ما ينتظر منه'**
  String get auditShow;

  /// No description provided for @auditOne.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get auditOne;

  /// No description provided for @auditReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get auditReference;

  /// No description provided for @auditDay.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get auditDay;

  /// No description provided for @auditParty.
  ///
  /// In ar, this message translates to:
  /// **'الطرف'**
  String get auditParty;

  /// No description provided for @auditGone.
  ///
  /// In ar, this message translates to:
  /// **'زالت في {day}: لم تعد في السجل.'**
  String auditGone(String day);

  /// No description provided for @auditDecision.
  ///
  /// In ar, this message translates to:
  /// **'القرار'**
  String get auditDecision;

  /// No description provided for @auditUndecided.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقل فيها شيء بعد'**
  String get auditUndecided;

  /// No description provided for @auditAccept.
  ///
  /// In ar, this message translates to:
  /// **'اقبله كما هو'**
  String get auditAccept;

  /// No description provided for @auditAgain.
  ///
  /// In ar, this message translates to:
  /// **'أعدها إلى الانتظار'**
  String get auditAgain;

  /// No description provided for @auditSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ القرار.'**
  String get auditSaved;

  /// No description provided for @auditNoLonger.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر السجل بعد هذا القرار، فعادت الملاحظة إلى الانتظار.'**
  String get auditNoLonger;

  /// No description provided for @auditDo.
  ///
  /// In ar, this message translates to:
  /// **'ما يُعمل'**
  String get auditDo;

  /// No description provided for @auditRule.
  ///
  /// In ar, this message translates to:
  /// **'كيف وُجدت'**
  String get auditRule;

  /// No description provided for @auditLines.
  ///
  /// In ar, this message translates to:
  /// **'سطور الحساب'**
  String get auditLines;

  /// No description provided for @auditDocument.
  ///
  /// In ar, this message translates to:
  /// **'المستند {name}'**
  String auditDocument(String name);

  /// No description provided for @auditWithheld.
  ///
  /// In ar, this message translates to:
  /// **'بعض المستند محجوب عنك.'**
  String get auditWithheld;

  /// No description provided for @auditItems.
  ///
  /// In ar, this message translates to:
  /// **'البنود'**
  String get auditItems;

  /// No description provided for @auditQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية {n}'**
  String auditQuantity(String n);

  /// No description provided for @auditEntry.
  ///
  /// In ar, this message translates to:
  /// **'القيد'**
  String get auditEntry;

  /// No description provided for @auditAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get auditAccount;

  /// No description provided for @auditDebit.
  ///
  /// In ar, this message translates to:
  /// **'مدين'**
  String get auditDebit;

  /// No description provided for @auditCredit.
  ///
  /// In ar, this message translates to:
  /// **'دائن'**
  String get auditCredit;

  /// No description provided for @lawTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف القانوني'**
  String get lawTitle;

  /// No description provided for @lawAboutAll.
  ///
  /// In ar, this message translates to:
  /// **'الكيانات ومن يملكها، ومواعيد القضايا والتراخيص والمراسلات'**
  String get lawAboutAll;

  /// No description provided for @lawWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{اقتراح ربط واحد ينتظر من يتحقق منه.} =2{اقتراحا ربط ينتظران من يتحقق منهما.} few{{n} اقتراحات ربط تنتظر من يتحقق منها.} other{{n} اقتراح ربط ينتظر من يتحقق منه.}}'**
  String lawWaiting(int n);

  /// No description provided for @lawNear.
  ///
  /// In ar, this message translates to:
  /// **'ما يقترب'**
  String get lawNear;

  /// No description provided for @lawNearNone.
  ///
  /// In ar, this message translates to:
  /// **'لا موعد قريب.'**
  String get lawNearNone;

  /// No description provided for @lawNearHidden.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد محجوبة عنك.'**
  String get lawNearHidden;

  /// No description provided for @lawNearWithout.
  ///
  /// In ar, this message translates to:
  /// **'لا تدخل هنا مواعيد ما لا تقرؤه: {what}'**
  String lawNearWithout(String what);

  /// No description provided for @lawDatesOnly.
  ///
  /// In ar, this message translates to:
  /// **'تظهر لك المواعيد وحدها. ملفات الكيانات محجوبة عنك.'**
  String get lawDatesOnly;

  /// No description provided for @lawOn.
  ///
  /// In ar, this message translates to:
  /// **'الموعد {day}'**
  String lawOn(String day);

  /// No description provided for @lawWas.
  ///
  /// In ar, this message translates to:
  /// **'كان الموعد {day}'**
  String lawWas(String day);

  /// No description provided for @lawEntities.
  ///
  /// In ar, this message translates to:
  /// **'الكيانات'**
  String get lawEntities;

  /// No description provided for @lawEntitiesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا كيان مكتوباً بعد.'**
  String get lawEntitiesNone;

  /// No description provided for @lawCompanyState.
  ///
  /// In ar, this message translates to:
  /// **'{company}: {state}'**
  String lawCompanyState(String company, String state);

  /// No description provided for @lawCompanyHidden.
  ///
  /// In ar, this message translates to:
  /// **'شركة محجوبة عنك'**
  String get lawCompanyHidden;

  /// No description provided for @lawStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ملف كيان'**
  String get lawStart;

  /// No description provided for @lawWithout.
  ///
  /// In ar, this message translates to:
  /// **'شركات لا كيان لها بعد'**
  String get lawWithout;

  /// No description provided for @lawEntity.
  ///
  /// In ar, this message translates to:
  /// **'الكيان'**
  String get lawEntity;

  /// No description provided for @lawAsNow.
  ///
  /// In ar, this message translates to:
  /// **'كما هو اليوم'**
  String get lawAsNow;

  /// No description provided for @lawAsWas.
  ///
  /// In ar, this message translates to:
  /// **'كما كان في {day}'**
  String lawAsWas(String day);

  /// No description provided for @lawPastNote.
  ///
  /// In ar, this message translates to:
  /// **'قراءة ليوم مضى. المواعيد والقضايا والربط حال اليوم، فلا تظهر.'**
  String get lawPastNote;

  /// No description provided for @lawToNow.
  ///
  /// In ar, this message translates to:
  /// **'ارجع إلى اليوم'**
  String get lawToNow;

  /// No description provided for @lawLater.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ لاحقاً'**
  String get lawLater;

  /// No description provided for @lawFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {day}'**
  String lawFrom(String day);

  /// No description provided for @lawUntil.
  ///
  /// In ar, this message translates to:
  /// **'حتى {day}'**
  String lawUntil(String day);

  /// No description provided for @lawSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {title}'**
  String lawSource(String title);

  /// No description provided for @lawSourceHidden.
  ///
  /// In ar, this message translates to:
  /// **'لها مصدر محجوب عنك'**
  String get lawSourceHidden;

  /// No description provided for @lawUnsourced.
  ///
  /// In ar, this message translates to:
  /// **'بلا مصدر مكتوب'**
  String get lawUnsourced;

  /// No description provided for @lawOpenSource.
  ///
  /// In ar, this message translates to:
  /// **'افتح المصدر'**
  String get lawOpenSource;

  /// No description provided for @lawIdentity.
  ///
  /// In ar, this message translates to:
  /// **'الهوية'**
  String get lawIdentity;

  /// No description provided for @lawDifferences.
  ///
  /// In ar, this message translates to:
  /// **'اختلاف مع صفحة الشركة'**
  String get lawDifferences;

  /// No description provided for @lawDifferencesNote.
  ///
  /// In ar, this message translates to:
  /// **'صحّح أيهما كُتب خطأً.'**
  String get lawDifferencesNote;

  /// No description provided for @lawHere.
  ///
  /// In ar, this message translates to:
  /// **'في الملف'**
  String get lawHere;

  /// No description provided for @lawThere.
  ///
  /// In ar, this message translates to:
  /// **'في صفحة الشركة'**
  String get lawThere;

  /// No description provided for @lawNotWritten.
  ///
  /// In ar, this message translates to:
  /// **'غير مكتوب'**
  String get lawNotWritten;

  /// No description provided for @lawAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى الملف'**
  String get lawAdd;

  /// No description provided for @lawFact.
  ///
  /// In ar, this message translates to:
  /// **'حقيقة في الملف'**
  String get lawFact;

  /// No description provided for @lawGaps.
  ///
  /// In ar, this message translates to:
  /// **'ما ينقص الملف'**
  String get lawGaps;

  /// No description provided for @lawWriteIt.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه'**
  String get lawWriteIt;

  /// No description provided for @lawHasNone.
  ///
  /// In ar, this message translates to:
  /// **'ليس له'**
  String get lawHasNone;

  /// No description provided for @lawNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get lawNotes;

  /// No description provided for @lawAccess.
  ///
  /// In ar, this message translates to:
  /// **'من يفتح الملف'**
  String get lawAccess;

  /// No description provided for @lawLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل الملف'**
  String get lawLog;

  /// No description provided for @lawLogNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب شيء بعد.'**
  String get lawLogNone;

  /// No description provided for @lawDiscard.
  ///
  /// In ar, this message translates to:
  /// **'احذف المسودة'**
  String get lawDiscard;

  /// No description provided for @lawDiscardBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف مسودة «{name}» ولا تعود.'**
  String lawDiscardBody(String name);

  /// No description provided for @lawProposal.
  ///
  /// In ar, this message translates to:
  /// **'ربط ينتظر التحقق: {company}'**
  String lawProposal(String company);

  /// No description provided for @lawProposedBy.
  ///
  /// In ar, this message translates to:
  /// **'اقترحه {who}'**
  String lawProposedBy(String who);

  /// No description provided for @lawUnknownEntity.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرف من كتب هوية الكيان كما هي الآن.'**
  String get lawUnknownEntity;

  /// No description provided for @lawUnknownCompany.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرف من كتب هوية الشركة كما هي الآن.'**
  String get lawUnknownCompany;

  /// No description provided for @lawVerifyLink.
  ///
  /// In ar, this message translates to:
  /// **'تحققت، هما واحد'**
  String get lawVerifyLink;

  /// No description provided for @lawRefuseLink.
  ///
  /// In ar, this message translates to:
  /// **'ليسا واحداً'**
  String get lawRefuseLink;

  /// No description provided for @lawOwners.
  ///
  /// In ar, this message translates to:
  /// **'الملكية'**
  String get lawOwners;

  /// No description provided for @lawPrivate.
  ///
  /// In ar, this message translates to:
  /// **'الملكية وما هو خاص محجوب عنك.'**
  String get lawPrivate;

  /// No description provided for @lawShares.
  ///
  /// In ar, this message translates to:
  /// **'الحصص'**
  String get lawShares;

  /// No description provided for @lawSharesLeft.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب مالك {left}'**
  String lawSharesLeft(String left);

  /// No description provided for @lawOpenFile.
  ///
  /// In ar, this message translates to:
  /// **'افتح ملفه'**
  String get lawOpenFile;

  /// No description provided for @lawClosed.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{وواحدة مغلقة} =2{واثنتان مغلقتان} other{و{n} مغلقة}}'**
  String lawClosed(int n);

  /// No description provided for @lawNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء.'**
  String get lawNone;

  /// No description provided for @lawCompanies.
  ///
  /// In ar, this message translates to:
  /// **'الشركات المرتبطة'**
  String get lawCompanies;

  /// No description provided for @lawCompaniesNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تُربط به شركة بعد.'**
  String get lawCompaniesNone;

  /// No description provided for @lawCompaniesHidden.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{وشركة محجوبة عنك} =2{وشركتان محجوبتان عنك} few{و{n} شركات محجوبة عنك} other{و{n} شركة محجوبة عنك}}'**
  String lawCompaniesHidden(int n);

  /// No description provided for @lawLink.
  ///
  /// In ar, this message translates to:
  /// **'اقترح ربط شركة'**
  String get lawLink;

  /// No description provided for @lawLinkBasis.
  ///
  /// In ar, this message translates to:
  /// **'على ماذا بُني (اختياري)'**
  String get lawLinkBasis;

  /// No description provided for @lawLinkAsk.
  ///
  /// In ar, this message translates to:
  /// **'اقترح'**
  String get lawLinkAsk;

  /// No description provided for @lawUnlink.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ الربط'**
  String get lawUnlink;

  /// No description provided for @lawRegistrations.
  ///
  /// In ar, this message translates to:
  /// **'التراخيص والتسجيلات'**
  String get lawRegistrations;

  /// No description provided for @lawCases.
  ///
  /// In ar, this message translates to:
  /// **'القضايا'**
  String get lawCases;

  /// No description provided for @lawLetters.
  ///
  /// In ar, this message translates to:
  /// **'المراسلات'**
  String get lawLetters;

  /// No description provided for @lawActs.
  ///
  /// In ar, this message translates to:
  /// **'المحاضر'**
  String get lawActs;

  /// No description provided for @lawCompany.
  ///
  /// In ar, this message translates to:
  /// **'ملف الشركة'**
  String get lawCompany;

  /// No description provided for @lawCompanyWaiting.
  ///
  /// In ar, this message translates to:
  /// **'اقتُرح ربطها بكيان، ولم يُتحقق منه بعد.'**
  String get lawCompanyWaiting;

  /// No description provided for @lawCompanyNone.
  ///
  /// In ar, this message translates to:
  /// **'لا كيان قانونياً مكتوباً لها.'**
  String get lawCompanyNone;

  /// No description provided for @lawFactsNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب شيء في ملفها بعد.'**
  String get lawFactsNone;

  /// No description provided for @lawUnknown.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{شيء واحد لا نعرفه عنه} =2{شيئان لا نعرفهما عنه} few{{n} أشياء لا نعرفها عنه} other{{n} شيئاً لا نعرفه عنه}}'**
  String lawUnknown(int n);

  /// No description provided for @lawLate.
  ///
  /// In ar, this message translates to:
  /// **'فيه موعد فات'**
  String get lawLate;

  /// No description provided for @lawVerifiedBy.
  ///
  /// In ar, this message translates to:
  /// **'تحقق منها {who}'**
  String lawVerifiedBy(String who);

  /// No description provided for @lawClosedBy.
  ///
  /// In ar, this message translates to:
  /// **'أنهاها {who}'**
  String lawClosedBy(String who);

  /// No description provided for @lawGive.
  ///
  /// In ar, this message translates to:
  /// **'امنح الوصول'**
  String get lawGive;

  /// No description provided for @lawGiveNobody.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد يُمنح الوصول الآن.'**
  String get lawGiveNobody;

  /// No description provided for @lawGiveTo.
  ///
  /// In ar, this message translates to:
  /// **'لمن'**
  String get lawGiveTo;

  /// No description provided for @lawGiveWhy.
  ///
  /// In ar, this message translates to:
  /// **'لماذا يحتاجه'**
  String get lawGiveWhy;

  /// No description provided for @lawGiveWhyMin.
  ///
  /// In ar, this message translates to:
  /// **'عشرة أحرف على الأقل'**
  String get lawGiveWhyMin;

  /// No description provided for @lawGiveUntil.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي في'**
  String get lawGiveUntil;

  /// No description provided for @lawGiveUntilHint.
  ///
  /// In ar, this message translates to:
  /// **'بلا يوم يبقى حتى يُسحب.'**
  String get lawGiveUntilHint;

  /// No description provided for @lawGiveReads.
  ///
  /// In ar, this message translates to:
  /// **'يقرأ الملف. واختر ما فوق القراءة:'**
  String get lawGiveReads;

  /// No description provided for @lawGrants.
  ///
  /// In ar, this message translates to:
  /// **'من مُنح الوصول'**
  String get lawGrants;

  /// No description provided for @lawGrantsNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُمنح لأحد.'**
  String get lawGrantsNone;

  /// No description provided for @lawThrough.
  ///
  /// In ar, this message translates to:
  /// **'من يفتحه بدوره'**
  String get lawThrough;

  /// No description provided for @lawThroughNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يُسحب من هنا: يفتحونه لأن أدوارهم تقرأ ملفات هذه الشركات.'**
  String get lawThroughNote;

  /// No description provided for @lawTake.
  ///
  /// In ar, this message translates to:
  /// **'اسحب الوصول'**
  String get lawTake;

  /// No description provided for @lawTakeFrom.
  ///
  /// In ar, this message translates to:
  /// **'سحب الوصول من {who}'**
  String lawTakeFrom(String who);

  /// No description provided for @lawGrantOn.
  ///
  /// In ar, this message translates to:
  /// **'قائم'**
  String get lawGrantOn;

  /// No description provided for @lawGrantLater.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ لاحقاً'**
  String get lawGrantLater;

  /// No description provided for @lawGrantEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهى'**
  String get lawGrantEnded;

  /// No description provided for @lawGrantTaken.
  ///
  /// In ar, this message translates to:
  /// **'سُحب'**
  String get lawGrantTaken;

  /// No description provided for @lawReads.
  ///
  /// In ar, this message translates to:
  /// **'يقرأ'**
  String get lawReads;

  /// No description provided for @lawGivenBy.
  ///
  /// In ar, this message translates to:
  /// **'منحه {who}'**
  String lawGivenBy(String who);

  /// No description provided for @lawTakenBy.
  ///
  /// In ar, this message translates to:
  /// **'سحبه {who}'**
  String lawTakenBy(String who);

  /// No description provided for @lawForCompany.
  ///
  /// In ar, this message translates to:
  /// **'يُقترح ربطه بـ{company}، ويتحقق منه غيرك.'**
  String lawForCompany(String company);

  /// No description provided for @lawHow.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي حدث'**
  String get lawHow;

  /// No description provided for @lawHowChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر'**
  String get lawHowChanged;

  /// No description provided for @lawHowWrong.
  ///
  /// In ar, this message translates to:
  /// **'كان خطأً'**
  String get lawHowWrong;

  /// No description provided for @lawHowFrom.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر من يوم'**
  String get lawHowFrom;

  /// No description provided for @lawHowWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما الخطأ الذي تصححه'**
  String get lawHowWhy;

  /// No description provided for @lawChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get lawChoose;

  /// No description provided for @lawRequired.
  ///
  /// In ar, this message translates to:
  /// **'{field} (لازم)'**
  String lawRequired(String field);

  /// No description provided for @lawFromDay.
  ///
  /// In ar, this message translates to:
  /// **'من يوم'**
  String get lawFromDay;

  /// No description provided for @lawFromHint.
  ///
  /// In ar, this message translates to:
  /// **'إن لم تعرف متى بدأت فاكتب أول يوم تعرف أنها صحيحة فيه.'**
  String get lawFromHint;

  /// No description provided for @lawFromChange.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي الحالية في الليلة التي قبله.'**
  String get lawFromChange;

  /// No description provided for @lawToDay.
  ///
  /// In ar, this message translates to:
  /// **'حتى يوم'**
  String get lawToDay;

  /// No description provided for @lawToHint.
  ///
  /// In ar, this message translates to:
  /// **'بلا يوم: ما زالت قائمة.'**
  String get lawToHint;

  /// No description provided for @lawLastDay.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم لها'**
  String get lawLastDay;

  /// No description provided for @lawSourceField.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get lawSourceField;

  /// No description provided for @lawSourceNote.
  ///
  /// In ar, this message translates to:
  /// **'موضعها في المصدر، أو من أين عُرفت'**
  String get lawSourceNote;

  /// No description provided for @lawWantsPaper.
  ///
  /// In ar, this message translates to:
  /// **'هذه تُكتب بورقتها.'**
  String get lawWantsPaper;

  /// No description provided for @lawWroteBy.
  ///
  /// In ar, this message translates to:
  /// **'كتبه {who}'**
  String lawWroteBy(String who);

  /// No description provided for @lawTwinTitle.
  ///
  /// In ar, this message translates to:
  /// **'مثله مكتوب'**
  String get lawTwinTitle;

  /// No description provided for @lawTwinGo.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه على أي حال'**
  String get lawTwinGo;

  /// No description provided for @lawPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get lawPaid;

  /// No description provided for @lawOwed.
  ///
  /// In ar, this message translates to:
  /// **'لم يُدفع'**
  String get lawOwed;

  /// No description provided for @lawPart.
  ///
  /// In ar, this message translates to:
  /// **'دُفع بعضه، وبقي {left}'**
  String lawPart(String left);

  /// No description provided for @lawWord.
  ///
  /// In ar, this message translates to:
  /// **'مكتوب بلا مستند'**
  String get lawWord;

  /// No description provided for @lawUnseen.
  ///
  /// In ar, this message translates to:
  /// **'مستنده محجوب عنك'**
  String get lawUnseen;

  /// No description provided for @lawVoid.
  ///
  /// In ar, this message translates to:
  /// **'لا يُحسب'**
  String get lawVoid;

  /// No description provided for @lawStateUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حاله غير معروفة'**
  String get lawStateUnknown;

  /// No description provided for @lawPaperNo.
  ///
  /// In ar, this message translates to:
  /// **'المستند {no}'**
  String lawPaperNo(String no);

  /// No description provided for @lawOpenPaper.
  ///
  /// In ar, this message translates to:
  /// **'افتح المستند'**
  String get lawOpenPaper;

  /// No description provided for @lawAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن القضية'**
  String get lawAbout;

  /// No description provided for @lawContested.
  ///
  /// In ar, this message translates to:
  /// **'ما اعتُرض به عليها'**
  String get lawContested;

  /// No description provided for @lawAboutUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب على أي قضية هذا الاعتراض أو الاستئناف.'**
  String get lawAboutUnknown;

  /// No description provided for @lawCosts.
  ///
  /// In ar, this message translates to:
  /// **'الكلفة'**
  String get lawCosts;

  /// No description provided for @lawCostsHidden.
  ///
  /// In ar, this message translates to:
  /// **'مبالغ القضية محجوبة عنك.'**
  String get lawCostsHidden;

  /// No description provided for @lawCostsNone.
  ///
  /// In ar, this message translates to:
  /// **'لا كلفة مكتوبة بعد.'**
  String get lawCostsNone;

  /// No description provided for @lawPaidIn.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع بـ{currency}'**
  String lawPaidIn(String currency);

  /// No description provided for @lawOwedNote.
  ///
  /// In ar, this message translates to:
  /// **'لم يُدفع: {amount}'**
  String lawOwedNote(String amount);

  /// No description provided for @lawCostsUnseen.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{سطر واحد مستنده محجوب عنك، ولم يدخل المجموع.} =2{سطران مستنداهما محجوبان عنك، ولم يدخلا المجموع.} other{{n} سطور مستنداتها محجوبة عنك، ولم تدخل المجموع.}}'**
  String lawCostsUnseen(int n);

  /// No description provided for @lawCostsVoid.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{سطر واحد لا يُحسب.} =2{سطران لا يُحسبان.} other{{n} سطور لا تُحسب.}}'**
  String lawCostsVoid(int n);

  /// No description provided for @lawCostAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف كلفة'**
  String get lawCostAdd;

  /// No description provided for @lawCostRemove.
  ///
  /// In ar, this message translates to:
  /// **'أخرجها من الكلفة'**
  String get lawCostRemove;

  /// No description provided for @lawCostPaper.
  ///
  /// In ar, this message translates to:
  /// **'وصل مستندها'**
  String get lawCostPaper;

  /// No description provided for @lawCostKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع الكلفة'**
  String get lawCostKind;

  /// No description provided for @lawCostDenied.
  ///
  /// In ar, this message translates to:
  /// **'يكتب كلفة القضية من يعدّلها.'**
  String get lawCostDenied;

  /// No description provided for @lawNoPapers.
  ///
  /// In ar, this message translates to:
  /// **'لا مستند مالياً يُختار الآن.'**
  String get lawNoPapers;

  /// No description provided for @lawByPaper.
  ///
  /// In ar, this message translates to:
  /// **'من مستند'**
  String get lawByPaper;

  /// No description provided for @lawByWord.
  ///
  /// In ar, this message translates to:
  /// **'بلا مستند'**
  String get lawByWord;

  /// No description provided for @lawPaper.
  ///
  /// In ar, this message translates to:
  /// **'المستند المالي'**
  String get lawPaper;

  /// No description provided for @lawAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get lawAmount;

  /// No description provided for @lawAmountIn.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ بـ{currency}'**
  String lawAmountIn(String currency);

  /// No description provided for @lawCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get lawCurrency;

  /// No description provided for @lawPaidOn.
  ///
  /// In ar, this message translates to:
  /// **'يوم الدفع'**
  String get lawPaidOn;

  /// No description provided for @lawActHead.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد المحضر'**
  String get lawActHead;

  /// No description provided for @lawActHidden.
  ///
  /// In ar, this message translates to:
  /// **'حال المحضر محجوبة عنك.'**
  String get lawActHidden;

  /// No description provided for @lawActDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة لم تُعتمد'**
  String get lawActDraft;

  /// No description provided for @lawActApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get lawActApproved;

  /// No description provided for @lawActCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get lawActCancelled;

  /// No description provided for @lawActRefused.
  ///
  /// In ar, this message translates to:
  /// **'رُدّ الطلب الأخير'**
  String get lawActRefused;

  /// No description provided for @lawActBlind.
  ///
  /// In ar, this message translates to:
  /// **'حُجب عنك بعض المحضر، فلا تعتمده ولا يُقال ما ينقصه.'**
  String get lawActBlind;

  /// No description provided for @lawActLacks.
  ///
  /// In ar, this message translates to:
  /// **'ينقصه'**
  String get lawActLacks;

  /// No description provided for @lawActPaper.
  ///
  /// In ar, this message translates to:
  /// **'ورقة المحضر'**
  String get lawActPaper;

  /// No description provided for @lawApprovedBy.
  ///
  /// In ar, this message translates to:
  /// **'اعتمده {who}'**
  String lawApprovedBy(String who);

  /// No description provided for @lawCancelledBy.
  ///
  /// In ar, this message translates to:
  /// **'ألغاه {who}'**
  String lawCancelledBy(String who);

  /// No description provided for @lawRefusedBy.
  ///
  /// In ar, this message translates to:
  /// **'ردّ الطلب {who}'**
  String lawRefusedBy(String who);

  /// No description provided for @lawWaitsApprove.
  ///
  /// In ar, this message translates to:
  /// **'طُلب اعتماده'**
  String get lawWaitsApprove;

  /// No description provided for @lawWaitsCancel.
  ///
  /// In ar, this message translates to:
  /// **'طُلب إلغاؤه'**
  String get lawWaitsCancel;

  /// No description provided for @lawAskedBy.
  ///
  /// In ar, this message translates to:
  /// **'طلبه {who}'**
  String lawAskedBy(String who);

  /// No description provided for @lawWaitsStale.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر المحضر بعد الطلب، فلا يُحسم. يُطلب من جديد.'**
  String get lawWaitsStale;

  /// No description provided for @lawApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد المحضر'**
  String get lawApprove;

  /// No description provided for @lawApproveCancel.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد الإلغاء'**
  String get lawApproveCancel;

  /// No description provided for @lawAsk.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الاعتماد'**
  String get lawAsk;

  /// No description provided for @lawAskCancel.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الإلغاء'**
  String get lawAskCancel;

  /// No description provided for @lawRests.
  ///
  /// In ar, this message translates to:
  /// **'لا يُلغى ما دام عليه'**
  String get lawRests;

  /// No description provided for @lawActWrites.
  ///
  /// In ar, this message translates to:
  /// **'اكتب في ملف الكيان: {what}'**
  String lawActWrites(String what);

  /// No description provided for @lawDividend.
  ///
  /// In ar, this message translates to:
  /// **'توزيع الأرباح'**
  String get lawDividend;

  /// No description provided for @lawDividendHidden.
  ///
  /// In ar, this message translates to:
  /// **'أرباح المحضر محجوبة عنك.'**
  String get lawDividendHidden;

  /// No description provided for @lawDivTotal.
  ///
  /// In ar, this message translates to:
  /// **'ما وُزّع'**
  String get lawDivTotal;

  /// No description provided for @lawDivLeft.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get lawDivLeft;

  /// No description provided for @lawDivOver.
  ///
  /// In ar, this message translates to:
  /// **'زاد عن النصيب'**
  String get lawDivOver;

  /// No description provided for @lawDivDue.
  ///
  /// In ar, this message translates to:
  /// **'النصيب'**
  String get lawDivDue;

  /// No description provided for @lawDivLoose.
  ///
  /// In ar, this message translates to:
  /// **'دُفع ولا يُعرف لمن'**
  String get lawDivLoose;

  /// No description provided for @lawDivLooseNote.
  ///
  /// In ar, this message translates to:
  /// **'لا تُكتب دفعة بعده حتى يُقال لمن هو.'**
  String get lawDivLooseNote;

  /// No description provided for @lawDivUnseen.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{دفعة واحدة مستندها محجوب عنك، فلا يُعرف كم بقي.} =2{دفعتان مستنداهما محجوبان عنك، فلا يُعرف كم بقي.} other{{n} دفعات مستنداتها محجوبة عنك، فلا يُعرف كم بقي.}}'**
  String lawDivUnseen(int n);

  /// No description provided for @lawPayments.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get lawPayments;

  /// No description provided for @lawPay.
  ///
  /// In ar, this message translates to:
  /// **'اكتب دفعة'**
  String get lawPay;

  /// No description provided for @lawPayDenied.
  ///
  /// In ar, this message translates to:
  /// **'لا تُكتب دفعة على هذا المحضر الآن.'**
  String get lawPayDenied;

  /// No description provided for @lawPayTo.
  ///
  /// In ar, this message translates to:
  /// **'المالك'**
  String get lawPayTo;

  /// No description provided for @lawPayRef.
  ///
  /// In ar, this message translates to:
  /// **'رقم التحويل أو الشيك (لازم)'**
  String get lawPayRef;

  /// No description provided for @lawPayRefIs.
  ///
  /// In ar, this message translates to:
  /// **'رقم التحويل {ref}'**
  String lawPayRefIs(String ref);

  /// No description provided for @lawPayUnknown.
  ///
  /// In ar, this message translates to:
  /// **'صاحبها غير معروف'**
  String get lawPayUnknown;

  /// No description provided for @lawPayLoose.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرف لمن هي من ملّاك يوم القرار.'**
  String get lawPayLoose;

  /// No description provided for @lawPayNotOwner.
  ///
  /// In ar, this message translates to:
  /// **'ليست لأحد من ملّاك يوم القرار.'**
  String get lawPayNotOwner;

  /// No description provided for @lawPayByName.
  ///
  /// In ar, this message translates to:
  /// **'تتبعه باسمه فقط: تغيّرت حصته بعدها ولا رقم هوية يثبتها.'**
  String get lawPayByName;

  /// No description provided for @lawSaidBy.
  ///
  /// In ar, this message translates to:
  /// **'قال لمن هي {who}'**
  String lawSaidBy(String who);

  /// No description provided for @lawSaidSome.
  ///
  /// In ar, this message translates to:
  /// **'قيل لمن هي'**
  String get lawSaidSome;

  /// No description provided for @lawLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي {amount}'**
  String lawLeft(String amount);

  /// No description provided for @lawUnpay.
  ///
  /// In ar, this message translates to:
  /// **'أزل الدفعة'**
  String get lawUnpay;

  /// No description provided for @lawWhose.
  ///
  /// In ar, this message translates to:
  /// **'لمن هذه الدفعة'**
  String get lawWhose;

  /// No description provided for @lawWhoseNone.
  ///
  /// In ar, this message translates to:
  /// **'ليست لأحد منهم'**
  String get lawWhoseNone;

  /// No description provided for @lawWhoseWhy.
  ///
  /// In ar, this message translates to:
  /// **'كيف عُرف لمن هي'**
  String get lawWhoseWhy;

  /// No description provided for @lawReply.
  ///
  /// In ar, this message translates to:
  /// **'الرد'**
  String get lawReply;

  /// No description provided for @lawLetterHidden.
  ///
  /// In ar, this message translates to:
  /// **'حال المراسلة محجوبة عنك.'**
  String get lawLetterHidden;

  /// No description provided for @lawReplyLate.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{تأخر يوماً} =2{تأخر يومين} few{تأخر {n} أيام} other{تأخر {n} يوماً}}'**
  String lawReplyLate(int n);

  /// No description provided for @lawMoreReplies.
  ///
  /// In ar, this message translates to:
  /// **'ردود أخرى'**
  String get lawMoreReplies;

  /// No description provided for @lawDrafts.
  ///
  /// In ar, this message translates to:
  /// **'ردود لم تُرسل'**
  String get lawDrafts;

  /// No description provided for @lawLetterAbout.
  ///
  /// In ar, this message translates to:
  /// **'ردّ على'**
  String get lawLetterAbout;

  /// No description provided for @lawReplyWaits.
  ///
  /// In ar, this message translates to:
  /// **'تنتظر رداً يُسجَّل أنه أُرسل.'**
  String get lawReplyWaits;

  /// No description provided for @lawReplyWrite.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الرد'**
  String get lawReplyWrite;

  /// No description provided for @lawPrivilege.
  ///
  /// In ar, this message translates to:
  /// **'السرية المهنية'**
  String get lawPrivilege;

  /// No description provided for @lawPrivileged.
  ///
  /// In ar, this message translates to:
  /// **'سرية مهنياً'**
  String get lawPrivileged;

  /// No description provided for @lawPrivilegeOff.
  ///
  /// In ar, this message translates to:
  /// **'ليست سرية مهنياً'**
  String get lawPrivilegeOff;

  /// No description provided for @lawPrivilegedMeans.
  ///
  /// In ar, this message translates to:
  /// **'لا يعرف بها إلا حامل إذنها.'**
  String get lawPrivilegedMeans;

  /// No description provided for @lawWithDocument.
  ///
  /// In ar, this message translates to:
  /// **'سريتها من الوثيقة التي هي ملفها، فتُرفع عن الوثيقة.'**
  String get lawWithDocument;

  /// No description provided for @lawMark.
  ///
  /// In ar, this message translates to:
  /// **'ضع السرية المهنية'**
  String get lawMark;

  /// No description provided for @lawMarkWhy.
  ///
  /// In ar, this message translates to:
  /// **'عمَّ هذه الورقة، ومع أي محامٍ'**
  String get lawMarkWhy;

  /// No description provided for @lawMarkNote.
  ///
  /// In ar, this message translates to:
  /// **'بعدها لا يراها إلا حامل إذنها.'**
  String get lawMarkNote;

  /// No description provided for @lawMarkCase.
  ///
  /// In ar, this message translates to:
  /// **'عن أي قضية'**
  String get lawMarkCase;

  /// No description provided for @lawMarkNoCase.
  ///
  /// In ar, this message translates to:
  /// **'ليست عن قضية'**
  String get lawMarkNoCase;

  /// No description provided for @lawLift.
  ///
  /// In ar, this message translates to:
  /// **'ارفع السرية'**
  String get lawLift;

  /// No description provided for @lawLiftNote.
  ///
  /// In ar, this message translates to:
  /// **'بعدها يراها كل من يرى سجلها.'**
  String get lawLiftNote;

  /// No description provided for @lawSame.
  ///
  /// In ar, this message translates to:
  /// **'الملف نفسه في مكان آخر'**
  String get lawSame;

  /// No description provided for @lawSameNote.
  ///
  /// In ar, this message translates to:
  /// **'وهناك بلا سرية: يفتحه من يصله.'**
  String get lawSameNote;

  /// No description provided for @lawSameUnseen.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{ومكان آخر محجوب عنك} =2{ومكانان محجوبان عنك} other{و{n} أماكن محجوبة عنك}}'**
  String lawSameUnseen(int n);

  /// No description provided for @lawPanelFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الملف القانوني. {why}'**
  String lawPanelFailed(String why);

  /// No description provided for @pickSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get pickSearch;

  /// No description provided for @pickNone.
  ///
  /// In ar, this message translates to:
  /// **'لا نتيجة.'**
  String get pickNone;

  /// No description provided for @errStepUpDeclined.
  ///
  /// In ar, this message translates to:
  /// **'لم تؤكَّد هويتك، فلم يُنفَّذ شيء.'**
  String get errStepUpDeclined;

  /// No description provided for @lawDiffers.
  ///
  /// In ar, this message translates to:
  /// **'مختلف'**
  String get lawDiffers;

  /// No description provided for @lawGiveFromHint.
  ///
  /// In ar, this message translates to:
  /// **'بلا يوم: يبدأ اليوم.'**
  String get lawGiveFromHint;

  /// No description provided for @lawSomeOf.
  ///
  /// In ar, this message translates to:
  /// **'يظهر {n} من {total}'**
  String lawSomeOf(int n, int total);

  /// No description provided for @closeNothingLeft.
  ///
  /// In ar, this message translates to:
  /// **'أُقفل حتى أمس، فلا يوم يُقفل الآن.'**
  String get closeNothingLeft;

  /// No description provided for @domainAccessUnknown.
  ///
  /// In ar, this message translates to:
  /// **'قد تغيب مداخل عن هذه القائمة: لم يُعرف ما تفتحه منها. {why}'**
  String domainAccessUnknown(String why);

  /// No description provided for @booksChartsFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر رسم هذه القائمة: {why}'**
  String booksChartsFailed(String why);

  /// No description provided for @formSavingTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ جارٍ'**
  String get formSavingTitle;

  /// No description provided for @formSavingBody.
  ///
  /// In ar, this message translates to:
  /// **'إن خرجت الآن فقد يُحفظ ما أرسلته ولا تعرف نتيجته.'**
  String get formSavingBody;

  /// No description provided for @formLeave.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get formLeave;

  /// No description provided for @formWait.
  ///
  /// In ar, this message translates to:
  /// **'انتظار النتيجة'**
  String get formWait;

  /// No description provided for @errMaybeSaved.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال، وقد يكون ما أرسلته حُفظ. تحقق منه أولاً، ولا تعد إرساله إلا إن لم تجده.'**
  String get errMaybeSaved;

  /// No description provided for @recordVersionMaybeMine.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الاتصال أثناء حفظ سابق، فقد يكون تعديلك حُفظ، أو عدّل السجل غيرك. حمّل نسخة الخادم وتحقق منها قبل أن تحفظ ثانية.'**
  String get recordVersionMaybeMine;

  /// No description provided for @logoutAllFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يؤكد الخادم خروج أجهزتك، وما زلت داخلاً هنا. أعد المحاولة، أو اخرج من هذا الجهاز وحده.'**
  String get logoutAllFailed;

  /// No description provided for @logoutAllTrackingStopped.
  ///
  /// In ar, this message translates to:
  /// **'وتوقف تتبع موقعك.'**
  String get logoutAllTrackingStopped;

  /// No description provided for @logoutTrackingUnsent.
  ///
  /// In ar, this message translates to:
  /// **'خرجت، ولم يؤكد الخادم وصول آخر نقاط تتبعك، ولن تُرسل.'**
  String get logoutTrackingUnsent;

  /// No description provided for @kpiTrendSay.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه: من {first} إلى {last}'**
  String kpiTrendSay(String first, String last);

  /// No description provided for @shortAbout.
  ///
  /// In ar, this message translates to:
  /// **'نحو {amount}'**
  String shortAbout(String amount);

  /// No description provided for @shortThousand.
  ///
  /// In ar, this message translates to:
  /// **'{n} ألف'**
  String shortThousand(String n);

  /// No description provided for @shortMillion.
  ///
  /// In ar, this message translates to:
  /// **'{n} مليون'**
  String shortMillion(String n);

  /// No description provided for @shortBillion.
  ///
  /// In ar, this message translates to:
  /// **'{n} مليار'**
  String shortBillion(String n);

  /// No description provided for @salesDays.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم في آخر ثلاثة عشر أسبوعاً'**
  String get salesDays;

  /// No description provided for @salesDayNone.
  ///
  /// In ar, this message translates to:
  /// **'صفر'**
  String get salesDayNone;

  /// No description provided for @salesDayMost.
  ///
  /// In ar, this message translates to:
  /// **'أكبر يوم {amount}'**
  String salesDayMost(String amount);

  /// No description provided for @salesDayLeast.
  ///
  /// In ar, this message translates to:
  /// **'أدنى يوم {amount}'**
  String salesDayLeast(String amount);

  /// No description provided for @salesDayDocs.
  ///
  /// In ar, this message translates to:
  /// **'مستندات هذا اليوم'**
  String get salesDayDocs;

  /// No description provided for @salesDaysTable.
  ///
  /// In ar, this message translates to:
  /// **'الأيام في جدول'**
  String get salesDaysTable;

  /// No description provided for @salesDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get salesDay;

  /// No description provided for @salesDayAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ ({currency})'**
  String salesDayAmount(String currency);

  /// No description provided for @cosTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقارنة الشركات'**
  String get cosTitle;

  /// No description provided for @cosAbout.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات كل شركة وأسابيعها بمقياس واحد'**
  String get cosAbout;

  /// No description provided for @cosEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شركة لها أرقام مبيعات.'**
  String get cosEmpty;

  /// No description provided for @cosPeriod.
  ///
  /// In ar, this message translates to:
  /// **'{period}، مقابل {before}.'**
  String cosPeriod(String period, String before);

  /// No description provided for @cosMore.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{شركة أخرى لا تظهر هنا} =2{شركتان أخريان لا تظهران هنا} few{{count} شركات أخرى لا تظهر هنا} other{{count} شركة أخرى لا تظهر هنا}}'**
  String cosMore(int count);

  /// No description provided for @cosSilent.
  ///
  /// In ar, this message translates to:
  /// **'شركات بلا أرقام'**
  String get cosSilent;

  /// No description provided for @cosWas.
  ///
  /// In ar, this message translates to:
  /// **'كان {amount}'**
  String cosWas(String amount);

  /// No description provided for @cosNoBefore.
  ///
  /// In ar, this message translates to:
  /// **'ما قبله غير معلوم'**
  String get cosNoBefore;

  /// No description provided for @cosWhy.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي غيّره'**
  String get cosWhy;

  /// No description provided for @cosWeeks.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{أسبوع واحد} =2{أسبوعان} few{{count} أسابيع} other{{count} أسبوعاً}}، {currency}'**
  String cosWeeks(int count, String currency);

  /// No description provided for @cosScale.
  ///
  /// In ar, this message translates to:
  /// **'المقياس واحد للشركات كلها: من {low} إلى {high}. المس أسبوعاً لترى أرقامه.'**
  String cosScale(String low, String high);

  /// No description provided for @cosWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get cosWeek;

  /// No description provided for @cosWeeksTable.
  ///
  /// In ar, this message translates to:
  /// **'الأسابيع في جدول'**
  String get cosWeeksTable;

  /// No description provided for @decTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفات القرار'**
  String get decTitle;

  /// No description provided for @decAbout.
  ///
  /// In ar, this message translates to:
  /// **'الخيارات ودليلها، وما كان متوقعاً وما حدث'**
  String get decAbout;

  /// No description provided for @decOne.
  ///
  /// In ar, this message translates to:
  /// **'ملف القرار'**
  String get decOne;

  /// No description provided for @decEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا ملف قرار تملك قراءته.'**
  String get decEmpty;

  /// No description provided for @decDueCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قرار حان يوم مراجعته} =2{قراران حان يوم مراجعتهما} few{{count} قرارات حان يوم مراجعتها} other{{count} قراراً حان يوم مراجعتها}}'**
  String decDueCount(int count);

  /// No description provided for @decReviewOn.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة {day}'**
  String decReviewOn(String day);

  /// No description provided for @decNoReview.
  ///
  /// In ar, this message translates to:
  /// **'لا يوم مراجعة'**
  String get decNoReview;

  /// No description provided for @decDue.
  ///
  /// In ar, this message translates to:
  /// **'حانت مراجعته'**
  String get decDue;

  /// No description provided for @decHidden.
  ///
  /// In ar, this message translates to:
  /// **'ما كُتب في هذا القرار محجوب عنك: الأسباب والمقياس والأقوال.'**
  String get decHidden;

  /// No description provided for @decHiddenWord.
  ///
  /// In ar, this message translates to:
  /// **'محجوب عنك'**
  String get decHiddenWord;

  /// No description provided for @decOptions.
  ///
  /// In ar, this message translates to:
  /// **'الخيارات'**
  String get decOptions;

  /// No description provided for @decMiddle.
  ///
  /// In ar, this message translates to:
  /// **'العلامة في منتصف كل شريط هي ترك الأمور كما هي. والرصيد يحسبه Hub من المعايير المكتوبة.'**
  String get decMiddle;

  /// No description provided for @decExpected.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع والنتيجة'**
  String get decExpected;

  /// No description provided for @decEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الدليل'**
  String get decEvidence;

  /// No description provided for @decWithheld.
  ///
  /// In ar, this message translates to:
  /// **'هناك دليل لا يمكنك الاطلاع عليه.'**
  String get decWithheld;

  /// No description provided for @decNoProof.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسند إلى هذا القرار دليل.'**
  String get decNoProof;

  /// No description provided for @decTasks.
  ///
  /// In ar, this message translates to:
  /// **'التنفيذ'**
  String get decTasks;

  /// No description provided for @decTasksHidden.
  ///
  /// In ar, this message translates to:
  /// **'لا تملك عرض المهام.'**
  String get decTasksHidden;

  /// No description provided for @decNoTasks.
  ///
  /// In ar, this message translates to:
  /// **'لا مهمة مرتبطة بهذا القرار.'**
  String get decNoTasks;

  /// No description provided for @decBefore.
  ///
  /// In ar, this message translates to:
  /// **'الجولات السابقة'**
  String get decBefore;

  /// No description provided for @decOnWeb.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد القرار وتسجيل نتيجته في Hub على الويب.'**
  String get decOnWeb;

  /// No description provided for @decSureHigh.
  ///
  /// In ar, this message translates to:
  /// **'الثقة عالية'**
  String get decSureHigh;

  /// No description provided for @decSureMedium.
  ///
  /// In ar, this message translates to:
  /// **'الثقة متوسطة'**
  String get decSureMedium;

  /// No description provided for @decSureLow.
  ///
  /// In ar, this message translates to:
  /// **'الثقة منخفضة'**
  String get decSureLow;

  /// No description provided for @decRound.
  ///
  /// In ar, this message translates to:
  /// **'الجولة {n}'**
  String decRound(int n);

  /// No description provided for @decLacks.
  ///
  /// In ar, this message translates to:
  /// **'قبل الاعتماد'**
  String get decLacks;

  /// No description provided for @decWhy.
  ///
  /// In ar, this message translates to:
  /// **'لماذا اختير «{name}»'**
  String decWhy(String name);

  /// No description provided for @decNoWhy.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب السبب.'**
  String get decNoWhy;

  /// No description provided for @decChosen.
  ///
  /// In ar, this message translates to:
  /// **'المختار'**
  String get decChosen;

  /// No description provided for @decAhead.
  ///
  /// In ar, this message translates to:
  /// **'المتقدم'**
  String get decAhead;

  /// No description provided for @decScore.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد {score} من 100'**
  String decScore(String score);

  /// No description provided for @decBetween.
  ///
  /// In ar, this message translates to:
  /// **'بين {low} و{high} متى عُرف الباقي'**
  String decBetween(String low, String high);

  /// No description provided for @decKnown.
  ///
  /// In ar, this message translates to:
  /// **'بلا رصيد بعد: المعروف عنه {pct}٪'**
  String decKnown(String pct);

  /// No description provided for @decBlocked.
  ///
  /// In ar, this message translates to:
  /// **'ممنوع: {why}'**
  String decBlocked(String why);

  /// No description provided for @decGain.
  ///
  /// In ar, this message translates to:
  /// **'ما يدرّه'**
  String get decGain;

  /// No description provided for @decWorst.
  ///
  /// In ar, this message translates to:
  /// **'في الحالة السيئة'**
  String get decWorst;

  /// No description provided for @decCashNeed.
  ///
  /// In ar, this message translates to:
  /// **'النقد اللازم'**
  String get decCashNeed;

  /// No description provided for @decRisk.
  ///
  /// In ar, this message translates to:
  /// **'الخطر'**
  String get decRisk;

  /// No description provided for @decMarks.
  ///
  /// In ar, this message translates to:
  /// **'المعايير'**
  String get decMarks;

  /// No description provided for @decMark.
  ///
  /// In ar, this message translates to:
  /// **'{name}، وزنه {weight}٪'**
  String decMark(String name, String weight);

  /// No description provided for @decBlocks.
  ///
  /// In ar, this message translates to:
  /// **'يمنع الخيار'**
  String get decBlocks;

  /// No description provided for @decNoMeasure.
  ///
  /// In ar, this message translates to:
  /// **'لم يُكتب بمَ تُقاس النتيجة.'**
  String get decNoMeasure;

  /// No description provided for @decHigher.
  ///
  /// In ar, this message translates to:
  /// **'الأعلى أفضل'**
  String get decHigher;

  /// No description provided for @decLower.
  ///
  /// In ar, this message translates to:
  /// **'الأقل أفضل'**
  String get decLower;

  /// No description provided for @decTolerance.
  ///
  /// In ar, this message translates to:
  /// **'الهامش {pct}٪'**
  String decTolerance(String pct);

  /// No description provided for @decWasBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل القرار'**
  String get decWasBefore;

  /// No description provided for @decWeExpected.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع'**
  String get decWeExpected;

  /// No description provided for @decHappened.
  ///
  /// In ar, this message translates to:
  /// **'ما حدث'**
  String get decHappened;

  /// No description provided for @decNotRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل'**
  String get decNotRecorded;

  /// No description provided for @decOff.
  ///
  /// In ar, this message translates to:
  /// **'الفارق عن المتوقع {pct}'**
  String decOff(String pct);

  /// No description provided for @decNotCause.
  ///
  /// In ar, this message translates to:
  /// **'تحرّك الرقم بعد القرار لا يثبت أن القرار هو الذي حرّكه.'**
  String get decNotCause;

  /// No description provided for @decSeen.
  ///
  /// In ar, this message translates to:
  /// **'شوهد {day}'**
  String decSeen(String day);

  /// No description provided for @decOpenRecord.
  ///
  /// In ar, this message translates to:
  /// **'افتح السجل'**
  String get decOpenRecord;

  /// No description provided for @decAgreedOn.
  ///
  /// In ar, this message translates to:
  /// **'اعتُمدت {day}'**
  String decAgreedOn(String day);

  /// No description provided for @decProofOf.
  ///
  /// In ar, this message translates to:
  /// **'عن «{name}»'**
  String decProofOf(String name);

  /// No description provided for @figuresTaskKept.
  ///
  /// In ar, this message translates to:
  /// **'المهمة محفوظة'**
  String get figuresTaskKept;

  /// No description provided for @wfDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم ونهايته'**
  String get wfDay;

  /// No description provided for @wfDayAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما بيدهم وما ينتظر وما انتهى، والبحث في أعمالهم'**
  String get wfDayAbout;

  /// No description provided for @wfDayNow.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get wfDayNow;

  /// No description provided for @wfDayOf.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String wfDayOf(String day);

  /// No description provided for @wfDayBack.
  ///
  /// In ar, this message translates to:
  /// **'عد إلى اليوم'**
  String get wfDayBack;

  /// No description provided for @wfDayPast.
  ///
  /// In ar, this message translates to:
  /// **'ما كان مفتوحاً في يوم مضى لا يُحفظ، فلا يُعرض هنا.'**
  String get wfDayPast;

  /// No description provided for @wfDayNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء في: {lists}'**
  String wfDayNone(String lists);

  /// No description provided for @wfDayHidden.
  ///
  /// In ar, this message translates to:
  /// **'{list}: {why}'**
  String wfDayHidden(String list, String why);

  /// No description provided for @wfFind.
  ///
  /// In ar, this message translates to:
  /// **'ابحث فيهم وفي أعمالهم'**
  String get wfFind;

  /// No description provided for @wfFound.
  ///
  /// In ar, this message translates to:
  /// **'نتائج «{q}»'**
  String wfFound(String q);

  /// No description provided for @wfFoundNone.
  ///
  /// In ar, this message translates to:
  /// **'لا موظف رقمي ولا عمل تراه بهذا الاسم.'**
  String get wfFoundNone;

  /// No description provided for @wfFoundOlder.
  ///
  /// In ar, this message translates to:
  /// **'بُحث في أحدث الأعمال وحدها.'**
  String get wfFoundOlder;

  /// No description provided for @wfLearning.
  ///
  /// In ar, this message translates to:
  /// **'المهارات والمعرفة'**
  String get wfLearning;

  /// No description provided for @wfLearningAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما يقرؤون به، وما اعتُمد لهم'**
  String get wfLearningAbout;

  /// No description provided for @wfLearningWeb.
  ///
  /// In ar, this message translates to:
  /// **'قراءة فقط. تُوقف المهارة وتُعتمد المعرفة في Hub على الويب.'**
  String get wfLearningWeb;

  /// No description provided for @wfLearningNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شركة تراها هنا'**
  String get wfLearningNone;

  /// No description provided for @wfSkills.
  ///
  /// In ar, this message translates to:
  /// **'المهارات'**
  String get wfSkills;

  /// No description provided for @wfSkillReads.
  ///
  /// In ar, this message translates to:
  /// **'تقرأ: {what}'**
  String wfSkillReads(String what);

  /// No description provided for @wfSkillStopped.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get wfSkillStopped;

  /// No description provided for @wfSkillStoppedBy.
  ///
  /// In ar, this message translates to:
  /// **'أوقفها {by} في {day}'**
  String wfSkillStoppedBy(String by, String day);

  /// No description provided for @wfSkillBy.
  ///
  /// In ar, this message translates to:
  /// **'يعمل بها: {who}'**
  String wfSkillBy(String who);

  /// No description provided for @wfSkillByNone.
  ///
  /// In ar, this message translates to:
  /// **'لا يعمل بها أحد ممن تراهم.'**
  String get wfSkillByNone;

  /// No description provided for @wfSkillUsed.
  ///
  /// In ar, this message translates to:
  /// **'مرات القراءة بها مؤخراً: {n}'**
  String wfSkillUsed(String n);

  /// No description provided for @wfSkillEmpty.
  ///
  /// In ar, this message translates to:
  /// **'منها بلا نتيجة: {n}'**
  String wfSkillEmpty(String n);

  /// No description provided for @wfSkillLast.
  ///
  /// In ar, this message translates to:
  /// **'آخرها {day}'**
  String wfSkillLast(String day);

  /// No description provided for @wfSkillsIdle.
  ///
  /// In ar, this message translates to:
  /// **'مهارات لا يعمل بها أحد ({n})'**
  String wfSkillsIdle(int n);

  /// No description provided for @wfKnowledge.
  ///
  /// In ar, this message translates to:
  /// **'المعرفة المعتمدة'**
  String get wfKnowledge;

  /// No description provided for @wfKnowledgeNone.
  ///
  /// In ar, this message translates to:
  /// **'لا معرفة معتمدة تراها في هذه الشركة.'**
  String get wfKnowledgeNone;

  /// No description provided for @wfKnowledgeOn.
  ///
  /// In ar, this message translates to:
  /// **'يقرؤونها'**
  String get wfKnowledgeOn;

  /// No description provided for @wfKnowledgeOff.
  ///
  /// In ar, this message translates to:
  /// **'لا يقرؤونها'**
  String get wfKnowledgeOff;

  /// No description provided for @wfKnowledgeUntil.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة حتى {day}'**
  String wfKnowledgeUntil(String day);

  /// No description provided for @wfKnowledgeBy.
  ///
  /// In ar, this message translates to:
  /// **'اعتمدها {by}'**
  String wfKnowledgeBy(String by);

  /// No description provided for @wfKnowledgeOffice.
  ///
  /// In ar, this message translates to:
  /// **'لمكتب {office} وحده'**
  String wfKnowledgeOffice(String office);

  /// No description provided for @wfPlans.
  ///
  /// In ar, this message translates to:
  /// **'خطط العمل'**
  String get wfPlans;

  /// No description provided for @wfPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة عمل'**
  String get wfPlan;

  /// No description provided for @wfPlanAsk.
  ///
  /// In ar, this message translates to:
  /// **'اطلب عملاً يُقسم عليهم'**
  String get wfPlanAsk;

  /// No description provided for @wfPlanAskDo.
  ///
  /// In ar, this message translates to:
  /// **'اعرض خطته'**
  String get wfPlanAskDo;

  /// No description provided for @wfPlanAskNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يبدأ شيء قبل أن ترى الخطوات وتسندها.'**
  String get wfPlanAskNote;

  /// No description provided for @wfPlanWhat.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب'**
  String get wfPlanWhat;

  /// No description provided for @wfPlanBy.
  ///
  /// In ar, this message translates to:
  /// **'طلبها {by}'**
  String wfPlanBy(String by);

  /// No description provided for @wfPlanHidden.
  ///
  /// In ar, this message translates to:
  /// **'نص الطلب محجوب عنك'**
  String get wfPlanHidden;

  /// No description provided for @wfPlanNever.
  ///
  /// In ar, this message translates to:
  /// **'لن يفعل موظف رقمي: {what}. ينجزه إنسان بعد القراءة.'**
  String wfPlanNever(String what);

  /// No description provided for @wfPlanBook.
  ///
  /// In ar, this message translates to:
  /// **'كتيّب العمل'**
  String get wfPlanBook;

  /// No description provided for @wfPlanBookNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعرف العمل من كلمات الطلب. اختر الأقرب إليه.'**
  String get wfPlanBookNone;

  /// No description provided for @wfPlanBookAmong.
  ///
  /// In ar, this message translates to:
  /// **'يشبه الطلب أكثر من عمل. اختر واحداً.'**
  String get wfPlanBookAmong;

  /// No description provided for @wfPlanBookAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الكتيّبات'**
  String get wfPlanBookAll;

  /// No description provided for @wfPlanBookOther.
  ///
  /// In ar, this message translates to:
  /// **'اختر كتيّباً آخر'**
  String get wfPlanBookOther;

  /// No description provided for @wfPlanBookSet.
  ///
  /// In ar, this message translates to:
  /// **'اختير الكتيّب'**
  String get wfPlanBookSet;

  /// No description provided for @wfPlanModel.
  ///
  /// In ar, this message translates to:
  /// **'اسأل نموذجاً (بكلفة)'**
  String get wfPlanModel;

  /// No description provided for @wfPlanModelAsk.
  ///
  /// In ar, this message translates to:
  /// **'سؤال نموذج عن الكتيّب؟'**
  String get wfPlanModelAsk;

  /// No description provided for @wfPlanModelBody.
  ///
  /// In ar, this message translates to:
  /// **'يُسأل مرة واحدة عن هذا الطلب، وله كلفة. ويبقى لك أن تختار غيره.'**
  String get wfPlanModelBody;

  /// No description provided for @wfPlanModelDo.
  ///
  /// In ar, this message translates to:
  /// **'اسأله'**
  String get wfPlanModelDo;

  /// No description provided for @wfPlanModelDone.
  ///
  /// In ar, this message translates to:
  /// **'أجاب النموذج'**
  String get wfPlanModelDone;

  /// No description provided for @wfPlanSteps.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات'**
  String get wfPlanSteps;

  /// No description provided for @wfPlanAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قُبل {n} من {all}'**
  String wfPlanAccepted(int n, int all);

  /// No description provided for @wfPlanNobody.
  ///
  /// In ar, this message translates to:
  /// **'بلا أحد'**
  String get wfPlanNobody;

  /// No description provided for @wfPlanWhoHidden.
  ///
  /// In ar, this message translates to:
  /// **'من بيده محجوب عنك'**
  String get wfPlanWhoHidden;

  /// No description provided for @wfPlanSkips.
  ///
  /// In ar, this message translates to:
  /// **'تمضي الخطة بلاها'**
  String get wfPlanSkips;

  /// No description provided for @wfPlanCostHidden.
  ///
  /// In ar, this message translates to:
  /// **'الكلفة محجوبة عنك'**
  String get wfPlanCostHidden;

  /// No description provided for @wfPlanWorkHidden.
  ///
  /// In ar, this message translates to:
  /// **'مهمتها لا تظهر لك'**
  String get wfPlanWorkHidden;

  /// No description provided for @wfPlanWhyNot.
  ///
  /// In ar, this message translates to:
  /// **'لا تُسند كما هي: {why}'**
  String wfPlanWhyNot(String why);

  /// No description provided for @wfPlanGive.
  ///
  /// In ar, this message translates to:
  /// **'أسند الخطوات'**
  String get wfPlanGive;

  /// No description provided for @wfPlanGiveAsk.
  ///
  /// In ar, this message translates to:
  /// **'إسناد الخطوات؟'**
  String get wfPlanGiveAsk;

  /// No description provided for @wfPlanGiveBody.
  ///
  /// In ar, this message translates to:
  /// **'تصير كل خطوة مهمة باسمك عند من يأخذها، وتبدأ كلفتها ضمن سقفه.'**
  String get wfPlanGiveBody;

  /// No description provided for @wfPlanGiven.
  ///
  /// In ar, this message translates to:
  /// **'أُسندت الخطوات'**
  String get wfPlanGiven;

  /// No description provided for @wfPlanDrop.
  ///
  /// In ar, this message translates to:
  /// **'اترك هذه الخطة'**
  String get wfPlanDrop;

  /// No description provided for @wfPlanDropAsk.
  ///
  /// In ar, this message translates to:
  /// **'ترك هذه الخطة؟'**
  String get wfPlanDropAsk;

  /// No description provided for @wfPlanDropBody.
  ///
  /// In ar, this message translates to:
  /// **'لا تُسند منها خطوة بعد ذلك.'**
  String get wfPlanDropBody;

  /// No description provided for @wfPlanDropped.
  ///
  /// In ar, this message translates to:
  /// **'تُركت الخطة'**
  String get wfPlanDropped;

  /// No description provided for @wfReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة المستقلة'**
  String get wfReview;

  /// No description provided for @wfReviewOf.
  ///
  /// In ar, this message translates to:
  /// **'{verdict}، راجعها {by}'**
  String wfReviewOf(String verdict, String by);

  /// No description provided for @wfReviewFault.
  ///
  /// In ar, this message translates to:
  /// **'نوع العيب'**
  String get wfReviewFault;

  /// No description provided for @wfReviewMine.
  ///
  /// In ar, this message translates to:
  /// **'تراجعها لأنه لا يد لك فيها.'**
  String get wfReviewMine;

  /// No description provided for @wfReviewOk.
  ///
  /// In ar, this message translates to:
  /// **'سليمة'**
  String get wfReviewOk;

  /// No description provided for @wfReviewOkAsk.
  ///
  /// In ar, this message translates to:
  /// **'المسودة سليمة؟'**
  String get wfReviewOkAsk;

  /// No description provided for @wfReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة، إن وُجدت'**
  String get wfReviewNote;

  /// No description provided for @wfReviewBad.
  ///
  /// In ar, this message translates to:
  /// **'فيها عيب'**
  String get wfReviewBad;

  /// No description provided for @wfReviewWhere.
  ///
  /// In ar, this message translates to:
  /// **'أين العيب؟'**
  String get wfReviewWhere;

  /// No description provided for @wfReviewSend.
  ///
  /// In ar, this message translates to:
  /// **'سجّل المراجعة'**
  String get wfReviewSend;

  /// No description provided for @wfReviewed.
  ///
  /// In ar, this message translates to:
  /// **'سُجلت المراجعة'**
  String get wfReviewed;

  /// No description provided for @wfFaultFigure.
  ///
  /// In ar, this message translates to:
  /// **'رقم خاطئ'**
  String get wfFaultFigure;

  /// No description provided for @wfFaultMissing.
  ///
  /// In ar, this message translates to:
  /// **'ناقصة'**
  String get wfFaultMissing;

  /// No description provided for @wfFaultUnclear.
  ///
  /// In ar, this message translates to:
  /// **'غير واضحة'**
  String get wfFaultUnclear;

  /// No description provided for @wfFaultOffTask.
  ///
  /// In ar, this message translates to:
  /// **'ليست المطلوب'**
  String get wfFaultOffTask;

  /// No description provided for @wfFaultOther.
  ///
  /// In ar, this message translates to:
  /// **'غير ذلك'**
  String get wfFaultOther;

  /// No description provided for @wfMandate.
  ///
  /// In ar, this message translates to:
  /// **'تفويض المالك'**
  String get wfMandate;

  /// No description provided for @wfMandateBy.
  ///
  /// In ar, this message translates to:
  /// **'كتبه {by}'**
  String wfMandateBy(String by);

  /// No description provided for @wfMandateUntil.
  ///
  /// In ar, this message translates to:
  /// **'يسري حتى {day}'**
  String wfMandateUntil(String day);

  /// No description provided for @wfMandateRounds.
  ///
  /// In ar, this message translates to:
  /// **'الجولات: {n} من {all}'**
  String wfMandateRounds(String n, String all);

  /// No description provided for @wfMandateWeb.
  ///
  /// In ar, this message translates to:
  /// **'يُكتب التفويض في Hub على الويب.'**
  String get wfMandateWeb;

  /// No description provided for @wfMandateTake.
  ///
  /// In ar, this message translates to:
  /// **'اسحب التفويض'**
  String get wfMandateTake;

  /// No description provided for @wfMandateTakeTitle.
  ///
  /// In ar, this message translates to:
  /// **'سحب تفويض {who}؟ يتوقف في الحال.'**
  String wfMandateTakeTitle(String who);

  /// No description provided for @wfMandateWhy.
  ///
  /// In ar, this message translates to:
  /// **'سبب السحب'**
  String get wfMandateWhy;

  /// No description provided for @wfMandateTakeDo.
  ///
  /// In ar, this message translates to:
  /// **'اسحبه الآن'**
  String get wfMandateTakeDo;

  /// No description provided for @wfMandateTaken.
  ///
  /// In ar, this message translates to:
  /// **'سُحب التفويض'**
  String get wfMandateTaken;

  /// No description provided for @wfVoices.
  ///
  /// In ar, this message translates to:
  /// **'آراء الموظفين الرقميين'**
  String get wfVoices;

  /// No description provided for @wfPapers.
  ///
  /// In ar, this message translates to:
  /// **'أوراق الموظفين الرقميين للاجتماع'**
  String get wfPapers;

  /// No description provided for @wfVoicesNote.
  ///
  /// In ar, this message translates to:
  /// **'آراء استشارية لا تغيّر القرار ولا خياراته. وكل قول بلا دليل موسوم.'**
  String get wfVoicesNote;

  /// No description provided for @wfPapersNote.
  ///
  /// In ar, this message translates to:
  /// **'ما يقترحونه لا يصير قراراً حتى يقرّه إنسان.'**
  String get wfPapersNote;

  /// No description provided for @wfVoicesNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسأل أحد بعد.'**
  String get wfVoicesNone;

  /// No description provided for @wfVoicesN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لم يُسأل أحد بعد} one{رأي واحد} two{رأيان} few{{n} آراء} many{{n} رأياً} other{{n} رأي}}'**
  String wfVoicesN(int n);

  /// No description provided for @wfPapersN.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لم يُسأل أحد بعد} one{ورقة واحدة} two{ورقتان} few{{n} أوراق} many{{n} ورقة} other{{n} ورقة}}'**
  String wfPapersN(int n);

  /// No description provided for @wfVoiceAsked.
  ///
  /// In ar, this message translates to:
  /// **'السؤال: {q}'**
  String wfVoiceAsked(String q);

  /// No description provided for @wfVoiceChanged.
  ///
  /// In ar, this message translates to:
  /// **'سُحب دليل بُني عليه هذا الرأي بعد كتابته.'**
  String get wfVoiceChanged;

  /// No description provided for @wfVoiceCase.
  ///
  /// In ar, this message translates to:
  /// **'في الجولة {n} من القرار'**
  String wfVoiceCase(int n);

  /// No description provided for @wfVoiceLines.
  ///
  /// In ar, this message translates to:
  /// **'ما اقترحه'**
  String get wfVoiceLines;

  /// No description provided for @wfVoiceLong.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, one{في الورقة سطر أطول من أن يُقرّ من هنا. اكتبه قراراً بنفسك.} two{في الورقة سطران أطول من أن يُقرّا من هنا. اكتبهما قراراً بنفسك.} few{في الورقة {n} سطور أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.} many{في الورقة {n} سطراً أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.} other{في الورقة {n} سطر أطول من أن تُقرّ من هنا. اكتبها قراراً بنفسك.}}'**
  String wfVoiceLong(int n);

  /// No description provided for @wfVoiceWork.
  ///
  /// In ar, this message translates to:
  /// **'افتح عمله'**
  String get wfVoiceWork;

  /// No description provided for @wfAdopt.
  ///
  /// In ar, this message translates to:
  /// **'أقرّه قراراً'**
  String get wfAdopt;

  /// No description provided for @wfAdoptAsk.
  ///
  /// In ar, this message translates to:
  /// **'إقرار هذا قراراً باسمك؟'**
  String get wfAdoptAsk;

  /// No description provided for @wfAdopted.
  ///
  /// In ar, this message translates to:
  /// **'أُقرّ'**
  String get wfAdopted;

  /// No description provided for @wfAdoptDone.
  ///
  /// In ar, this message translates to:
  /// **'كُتب في سجل القرارات باسمك'**
  String get wfAdoptDone;

  /// No description provided for @wfVoicesAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن رأيهم'**
  String get wfVoicesAsk;

  /// No description provided for @wfPapersAsk.
  ///
  /// In ar, this message translates to:
  /// **'اطلب ورقة للاجتماع'**
  String get wfPapersAsk;

  /// No description provided for @wfVoicesWho.
  ///
  /// In ar, this message translates to:
  /// **'من تسأل؟ حتى {n}'**
  String wfVoicesWho(int n);

  /// No description provided for @wfVoicesQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤال محدد (اختياري)'**
  String get wfVoicesQuestion;

  /// No description provided for @wfVoicesCap.
  ///
  /// In ar, this message translates to:
  /// **'سقف كلفة الجلسة كلها بالدولار'**
  String get wfVoicesCap;

  /// No description provided for @wfVoicesCapNote.
  ///
  /// In ar, this message translates to:
  /// **'يُقسم عليهم بالتساوي.'**
  String get wfVoicesCapNote;

  /// No description provided for @wfVoicesDo.
  ///
  /// In ar, this message translates to:
  /// **'اسألهم'**
  String get wfVoicesDo;

  /// No description provided for @wfVoicesAsked.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل السؤال'**
  String get wfVoicesAsked;

  /// No description provided for @lawChanges.
  ///
  /// In ar, this message translates to:
  /// **'ما تغيّر في النصوص الرسمية'**
  String get lawChanges;

  /// No description provided for @lawChangesWait.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر من ينظر فيه: {n}'**
  String lawChangesWait(int n);

  /// No description provided for @lawChangesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا تغيّر ينتظر النظر.'**
  String get lawChangesNone;

  /// No description provided for @lawChangesShown.
  ///
  /// In ar, this message translates to:
  /// **'المعروض أقدم {n} من {all}.'**
  String lawChangesShown(int n, int all);

  /// No description provided for @lawChangesWeb.
  ///
  /// In ar, this message translates to:
  /// **'قراءة فقط. يُسجَّل النظر في التغيّر في Hub على الويب.'**
  String get lawChangesWeb;

  /// No description provided for @lawChangeSeen.
  ///
  /// In ar, this message translates to:
  /// **'رُصد في {day}'**
  String lawChangeSeen(String day);

  /// No description provided for @lawChangeSince.
  ///
  /// In ar, this message translates to:
  /// **'آخر قراءة قبله في {day}'**
  String lawChangeSince(String day);

  /// No description provided for @lawChangeGone.
  ///
  /// In ar, this message translates to:
  /// **'ما ذهب: {n}'**
  String lawChangeGone(int n);

  /// No description provided for @lawChangeNew.
  ///
  /// In ar, this message translates to:
  /// **'ما جدّ: {n}'**
  String lawChangeNew(int n);

  /// No description provided for @lawChangeLine.
  ///
  /// In ar, this message translates to:
  /// **'سطر {n}'**
  String lawChangeLine(String n);

  /// No description provided for @lawChangeKept.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ منها {n} من {all}.'**
  String lawChangeKept(int n, int all);

  /// No description provided for @lawChangeRules.
  ///
  /// In ar, this message translates to:
  /// **'قواعد معتمدة تستند إليه'**
  String get lawChangeRules;

  /// No description provided for @lawChangeNoRules.
  ///
  /// In ar, this message translates to:
  /// **'لم تستند إليه قاعدة معتمدة وقت رصده.'**
  String get lawChangeNoRules;

  /// No description provided for @lawRuleWaits.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج نظراً'**
  String get lawRuleWaits;

  /// No description provided for @lawRules.
  ///
  /// In ar, this message translates to:
  /// **'القواعد المعتمدة'**
  String get lawRules;

  /// No description provided for @lawRulesAbout.
  ///
  /// In ar, this message translates to:
  /// **'ما تقوله عن هذا الكيان'**
  String get lawRulesAbout;

  /// No description provided for @lawRulesOn.
  ///
  /// In ar, this message translates to:
  /// **'في {day}'**
  String lawRulesOn(String day);

  /// No description provided for @lawRulesCovers.
  ///
  /// In ar, this message translates to:
  /// **'ما تغطّيه'**
  String get lawRulesCovers;

  /// No description provided for @lawRulesLacks.
  ///
  /// In ar, this message translates to:
  /// **'ما لا تغطّيه'**
  String get lawRulesLacks;

  /// No description provided for @lawRulesCountry.
  ///
  /// In ar, this message translates to:
  /// **'الدولة: {code}'**
  String lawRulesCountry(String code);

  /// No description provided for @lawRulesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا قاعدة معتمدة تسري في هذا اليوم. لا يعني هذا أن لا شيء يلزم.'**
  String get lawRulesNone;

  /// No description provided for @lawRuleVersion.
  ///
  /// In ar, this message translates to:
  /// **'{rule}، النسخة {n}'**
  String lawRuleVersion(String rule, int n);

  /// No description provided for @lawRuleReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج نظراً: {why}'**
  String lawRuleReview(String why);

  /// No description provided for @lawRuleMissing.
  ///
  /// In ar, this message translates to:
  /// **'ينقصنا'**
  String get lawRuleMissing;

  /// No description provided for @lawRuleUnverified.
  ///
  /// In ar, this message translates to:
  /// **'بُني على ما لم يُتحقَّق منه.'**
  String get lawRuleUnverified;

  /// No description provided for @lawRuleFrom.
  ///
  /// In ar, this message translates to:
  /// **'تسري من {day}'**
  String lawRuleFrom(String day);

  /// No description provided for @lawRuleUntil.
  ///
  /// In ar, this message translates to:
  /// **'حتى {day}'**
  String lawRuleUntil(String day);

  /// No description provided for @lawRuleSources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get lawRuleSources;

  /// No description provided for @lawRuleQuestions.
  ///
  /// In ar, this message translates to:
  /// **'ما ليس في الملف'**
  String get lawRuleQuestions;

  /// No description provided for @lawRuleQuestionsWeb.
  ///
  /// In ar, this message translates to:
  /// **'تُجاب في Hub على الويب، ويُحسب بها هناك.'**
  String get lawRuleQuestionsWeb;

  /// No description provided for @wfVoicesEarlier.
  ///
  /// In ar, this message translates to:
  /// **'سؤالك السابق كان قد وصل، فلم يُرسل هذا.'**
  String get wfVoicesEarlier;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
