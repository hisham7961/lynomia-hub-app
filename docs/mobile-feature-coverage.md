# مصفوفة تغطية القدرات (§124)

المصدر: `contracts/mobile-capabilities.json` (١٩٨ نداءً على ١٧٩ مساراً · خلفية v2.639.0). الحالة:
`IMPLEMENTED` مبنية ومختبرة · `NOT_APPLICABLE` ليست شاشة جوال بطبيعتها ·
`BLOCKED_EXTERNAL_CONFIG` تنتظر اعتماداً خارجياً فقط · `BACKEND_GAP` فجوة عقد.

| قدرة الخلفية | العقد | موضع التطبيق | مدخل الواجهة | سياسة الاتصال | الاختبارات | الحالة |
|---|---|---|---|---|---|---|
| دخول/MFA/تحديث/خروج/خروج شامل | `auth/login,mfa/verify,refresh,logout,logout-all` | `core/auth` | شاشة الدخول + حسابي | ONLINE | auth_flow + api_client | IMPLEMENTED (القفل البيومتري لم يُجرَّب على جهاز) |
| الدخول برمز استرداد | `auth/login` (`details.methods`), `auth/mfa/verify` | `RecoveryCode` + شاشة الدخول | «ليس معي الهاتف»، حين يعلن الخادم `recovery` | ONLINE (لا يُحفظ ولا يُسجَّل ولا يعاد إرساله) | `login_recovery_test` | IMPLEMENTED (الخادم يعلنه من v2.640.0، وعلى v2.639.0 لا يظهر شيء) |
| جلسات الجوال + إبطال | `auth/sessions[,/{id}]` | `AuthRepository.sessions/revoke` | حسابي ← الجلسات | ONLINE | auth_flow | IMPLEMENTED |
| التصعيد | `auth/step-up` | `runWithStepUp` | حوار عند 428 | ONLINE | auth_flow | IMPLEMENTED |
| app-config/health | `app-config`, `health` | `AppConfigRepository` + `ResumeCoordinator` | بوابة الإقلاع + العودة للواجهة (صيانة/إصدار أحدث) | عامة | auth_flow + `platform_app_test` | IMPLEMENTED |
| bootstrap/context/navigation | `bootstrap,context,navigation` | `BootstrapRepository`/`AccountState` | الإقلاع + المجالات + مبدل السياق | ETag | widget + وحدات | IMPLEMENTED |
| المخطط | `schema[,/modules]` | `ModuleRepository.schema` | كل شاشات المحرك | ETag | module_engine | IMPLEMENTED |
| CRUD العام (٧، ومعه `versions`) | `{module}…` | `ModuleRepository` | قائمة/سجل/نموذج عامة | ONLINE + خبيئة قراءة | module_engine + widget | IMPLEMENTED |
| الإجراءات (٢) | `{module}/{id}/actions…` | `ModuleRepository.actions/runAction` | تبويب الإجراءات | ONLINE | module_engine | IMPLEMENTED |
| المزامنة | `sync/{module}` | `SyncEngine` + `SyncScheduler` | فتح القائمة والعودة للواجهة ← قائمة بلا اتصال بتاريخها | حسب `sync_class` | sync_engine + `platform_app_test` | IMPLEMENTED |
| البيت | `home` | `HomeRepository` | الرئيسية + مهامي | ONLINE | widget | IMPLEMENTED |
| البحث | `search` | `SearchRepository` | وجهة البحث | ONLINE | comm + widget | IMPLEMENTED |
| الإشعارات (٥) | `notifications…` | `NotificationRepository` | شاشة الإشعارات + شارات | ONLINE (مؤشر) | comm + widget | IMPLEMENTED |
| التعليقات (٩) | `comments…` (رد/تفاعل/تثبيت/حل/تعديل/حذف/إلى مهمة) | `CommentRepository` | تبويب تعليقات السجل | ONLINE | comm | IMPLEMENTED |
| DM (١٠) | `dm/threads…` | `DmRepository` | الرسائل (سؤال بالمؤشر والشاشة ظاهرة) | ONLINE | comm + `workflow_app_test` | IMPLEMENTED (بلا «يكتب الآن») |
| الاعتمادات (٤) | `approvals…` | `ApprovalRepository` | طابور/تفصيل/حسم | ONLINE | comm | IMPLEMENTED |
| التفضيلات (٣) | `prefs[,/pin]` | `PrefsRepository` | حسابي (كتم/مثبتات) وتثبيت السجل | ONLINE | `platform_app_test` | IMPLEMENTED |
| الملفات (٨) | `files/…`, `attachments[,/{id}]` | `FileRepository` + `AttachmentsPanel` | تبويب المرفقات | ONLINE | comm + widget | IMPLEMENTED (رفع مقطع وتنزيل؛ `files/attach` و`stream` غير مستعملين) |
| الماسح | `identity/resolve/{q}` | `IdentityRepository` + الماسح | أيقونة الرأس | ONLINE | comm + `workflow_app_test` | IMPLEMENTED (كان لا يجد شيئاً على خادم حقيقي حتى v1.1.0) |
| التتبع (٣) | `tracking/…` | `TrackingRepository` + شاشة التتبع | حسابي ← التتبع | ONLINE (دفعات بمفتاح ثابت؛ الشاشة مفتوحة) | `tracking_session_test` | IMPLEMENTED (كان لا يحفظ شيئاً على خادم حقيقي حتى v1.1.0؛ لم يُجرَّب على جهاز) |
| تسجيل الدفع (٢) | `push/register,unregister` | `PushRegistrar` + `FcmPushProvider` | تلقائي عند الدخول/الخروج، والحالة في حسابي | ONLINE | `push_fcm_test` + `platform_app_test` | BLOCKED_EXTERNAL_CONFIG (الشيفرة جاهزة؛ لا قيم `FIREBASE_*` ولا مفتاح APNs، ولم يصل إشعار إلى جهاز) |
| إدارة الدفع (٢) | `push/admin/status,test` | — | — | — | — | NOT_APPLICABLE (إدارة مالك — مركز المنصة ويب §98) |
| openapi.json | `openapi.json` | `contracts/mobile-openapi.json` | لقطة عقد + أداة تحديث | عامة | contract tests | IMPLEMENTED (لقطة) |
| تفعيل حساب العميل (٢) | `activation/{token}[,/complete]` | `ActivationRepository` + شاشة التفعيل | رابط عميق `/activate/{token}` (عام) | ONLINE (عامة) | client_experience | IMPLEMENTED |
| بوابة العميل (١٠) | `portal/home,engagements,projects[,/{id}],documents[,/{id}],invoices[,/{id}],conversations[,/{id}]` | `PortalRepository` + `ClientShell` وشاشات البوابة | قشرة حساب العميل كاملة | ONLINE (لا تخبئة — عالم حي) | client_experience + عزل القشرة | IMPLEMENTED |
| إدارة أعضاء العميل (٤) | `clients/{client}/members…` | `ClientMembersRepository` + شاشة الأعضاء | سجل وحدة clients ← «أعضاء العميل» | ONLINE (+ تصعيد بالغرض) | client_experience | IMPLEMENTED |
| يوم العمل والحضور (٣) | `attendance/today,check-in,check-out`, `work/today` | `WorkRepository` | مهامي ← يوم العمل | ONLINE (موقع بموافقة لكل ضغطة) | `workflow_app_test` | IMPLEMENTED |
| التقارير (٢) | `reports…` | `WorkRepository` | يوم العمل ← التقارير | ONLINE | `work_screens_test` | IMPLEMENTED |
| المواعيد (٢) | `calendar`, `alerts` | `WorkRepository` | مهامي ← المواعيد | ONLINE | `work_screens_test` | IMPLEMENTED |
| عهدتي ووثائقي | `me/custody`, `me/documents[,/{id}/file]` | `WorkRepository` | حسابي/المجالات ← العهدة | ONLINE | `work_screens_test` | IMPLEMENTED |
| تسليم العهدة (٤) | `custody/{id}/…` | `RecordExtras` | إجراءات سجل الأصل | ONLINE + تصعيد | `live_and_ops_test` | IMPLEMENTED (كان يُرفض دائماً لغياب التاريخ حتى v1.1.0) |
| قرار الإجازة (٢) | `leaves/{id}/decision,decide` | `RecordExtras` | إجراءات سجل الإجازة، وسبب غيابها | ONLINE | screens + `workflow_app_test` | IMPLEMENTED |
| المالية (٥) | `fin/{id}/pay…`, `quotes/{id}/send,accept`, `purchases/{id}/receive` | `RecordExtras` | إجراءات السجل | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED («بلا حساب» وتنبيه الحساب الذي لا يظهر: حين يعيد الخادم `no_bank_id` و`document_bank_unlisted`، وهما بعد v2.639.0) |
| الجرد (٦) | `inventory/sessions…` | `InventoryRepository` | الماسح/المجالات ← الجرد | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED |
| القنوات والمجموعات | `conversations…`, `groups…` | `ChannelRepository` | الرسائل ← القنوات | ONLINE | `work_screens_test`, `live_and_ops_test` (الأدوار)، `workflow_app_test` (توسيع مجموعة) | IMPLEMENTED (بلا مؤشر «يكتب الآن») |
| المحفوظات (٣) | `saved` | `ChannelRepository` | الرسائل ← المحفوظات | ONLINE | `live_and_ops_test` | IMPLEMENTED |
| بحث الرسائل | `search/messages` | `ChannelRepository` | البحث ← الرسائل | ONLINE | screens (الوجهة) | IMPLEMENTED |
| اسأل Hub (٦) | `ask…` | `AskRepository` | البحث ← اسأل | ONLINE | `live_and_ops_test`, `api_client_test` | IMPLEMENTED (`ask/stream`: المراحل حية، والرد كامل بعد التحقق من مصادره) |
| مراكز التشغيل (١٢) | `ops/…` | `OpsRepository` | المجالات ← مراكز التشغيل | ONLINE + تصعيد | `work_screens_test` (المسارات والأمن)، `live_and_ops_test` (النشاط والفريق والمؤشرات)، والباقي معاينة | IMPLEMENTED |
| مبيعات الشركة (٤) | `ops/sales[/evidence·/followup·/followup/reject]` | `OpsRepository.sales*` | المجالات ← مبيعات الشركة، والإشعار، واسأل Hub | ONLINE | `sales_app_test` | IMPLEMENTED |
| دفاتر الشركة (٥) | `ops/books[/statement/{kind}·/aging·/lines·/receipts]` | `OpsRepository.books*` | المجالات ← دفاتر الشركة، والإشعار، واسأل Hub | ONLINE | `company_app_test` | IMPLEMENTED |
| ماذا سينفد ومتى (٤) | `ops/stock[/item·/followup·/followup/reject]` | `OpsRepository.stock*` | المجالات ← ماذا سينفد ومتى، والإشعار، واسأل Hub | ONLINE | `company_app_test` | IMPLEMENTED |
| عملاؤنا ومن نخسره (٤) | `ops/customers[/list·/followup·/followup/reject]` | `OpsRepository.customers*` | المجالات ← عملاؤنا ومن نخسره، والإشعار، واسأل Hub | ONLINE | `company_app_test` | IMPLEMENTED |
| الموظفون الرقميون (٧) | `ops/workforce[/{deployment}·/tasks/{task}·/runs/{run}/accept·/return·/holds·/holds/{hold}/lift]` | `OpsRepository.workforce*` | المجالات ← الموظفون الرقميون، والإشعار، وسجل المهمة وقائمتها | ONLINE | `workforce_app_test` | IMPLEMENTED (الشروط وإسناد العمل من الويب: لا مسار لهما) |
| الخطط (٤) | `ops/plans[/{id}·/{id}/reviews·/{id}/reviews/{rid}]` | `OpsRepository.plan*` | المجالات ← الخطة الاستراتيجية، والإشعار | ONLINE | `plans_app_test` | IMPLEMENTED (قراءة ومراجعة؛ الكتابة والاعتماد من الويب) |
| الامتثال والالتزامات (٥) | `ops/compliance[/{module}/{id}·/{module}/{id}/evidence]`, `ops/{what}/followup[/reject]` | `OpsRepository.compliance/duty/attachEvidence/dutiesFollowUp` | المجالات ← الامتثال والالتزامات، والإشعار، وأعلى سجل الالتزام والتزام العقد والخطر والسياسة | ONLINE (الدليل بمفتاح ثابت) | `duties_app_test` | IMPLEMENTED (سحب الدليل وإسناد السجل من الويب) |
| خطط الاستمرارية (٣) | `ops/continuity[/{id}·/{id}/exercises]` | `OpsRepository.continuity*` | المجالات ← خطط الاستمرارية، والإشعار | ONLINE | `duties_app_test` | IMPLEMENTED (قراءة وتسجيل تمرين ومتابعة؛ الكتابة والاعتماد من الويب) |
| طلبات دعم العميل (٤) | `portal/tickets…` | `PortalRepository` | بيت العميل ← طلبات الدعم | ONLINE | screens | IMPLEMENTED |
| الحضور الآني | `presence`, `…/typing` | — | — | — | — | NOT_APPLICABLE (أُزيل بقرار موثق؛ يلزمه اتصال حي) |

## الحصيلة

- الخلفية v2.639.0: **198 نداءً على 179 مساراً**. اختبار
  `test/contract/` يقابل كل نداء حرفي في `lib/` بمساره في العقد، وكل نداء في
  العقد إما مستعمل وإما في قائمة المتروك عمداً بسببه.
- **بلا واجهة عمداً:** إدارة الدفع للمالك، الحضور الآني و«يكتب الآن» —
  وكلها متاحة في الويب. و`ask` و`context` و`schema/modules` و`work/daily-report`
  و`openapi.json` و`files/attach` يغني عنها `ask/stream` و`bootstrap` و`schema` و`work/today?date=`
  ولقطة العقد والرفع المقطع.
- **BLOCKED_EXTERNAL_CONFIG:** تفعيل مزود الدفع الحقيقي (FCM/APNs).
- **فجوات العقد:** `docs/backend-change-requests.md`.
- «مبني + معاينة» يعني أن الشاشة رُسمت من بيانات خادم تجريبي وروجعت، بلا
  اختبار سلوك خاص بها بعد.
