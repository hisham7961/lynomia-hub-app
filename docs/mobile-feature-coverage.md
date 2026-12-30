# مصفوفة تغطية القدرات (§124)

المصدر: `contracts/mobile-capabilities.json` (١٦٢ نداءً على ١٤٣ مساراً · خلفية v2.635.2). الحالة:
`IMPLEMENTED` مبنية ومختبرة · `NOT_APPLICABLE` ليست شاشة جوال بطبيعتها ·
`BLOCKED_EXTERNAL_CONFIG` تنتظر اعتماداً خارجياً فقط · `BACKEND_GAP` فجوة عقد.

| قدرة الخلفية | العقد | موضع التطبيق | مدخل الواجهة | سياسة الاتصال | الاختبارات | الحالة |
|---|---|---|---|---|---|---|
| دخول/MFA/تحديث/خروج/خروج شامل | `auth/login,mfa/verify,refresh,logout,logout-all` | `core/auth` | شاشة الدخول + حسابي | ONLINE | auth_flow + api_client | IMPLEMENTED |
| جلسات الجوال + إبطال | `auth/sessions[,/{id}]` | `AuthRepository.sessions/revoke` | حسابي ← الجلسات | ONLINE | auth_flow | IMPLEMENTED |
| التصعيد | `auth/step-up` | `runWithStepUp` | حوار عند 428 | ONLINE | auth_flow | IMPLEMENTED |
| app-config/health | `app-config`, `health` | `AppConfigRepository` | بوابة الإقلاع | عامة | auth_flow + widget | IMPLEMENTED (health يُستدل به عند الحاجة عبر app-config نفسه) |
| bootstrap/context/navigation | `bootstrap,context,navigation` | `BootstrapRepository`/`AccountState` | الإقلاع + المجالات + مبدل السياق | ETag | widget + وحدات | IMPLEMENTED |
| المخطط | `schema[,/modules]` | `ModuleRepository.schema` | كل شاشات المحرك | ETag | module_engine | IMPLEMENTED |
| CRUD العام (٧، ومعه `versions`) | `{module}…` | `ModuleRepository` | قائمة/سجل/نموذج عامة | ONLINE + خبيئة قراءة | module_engine + widget | IMPLEMENTED |
| الإجراءات (٢) | `{module}/{id}/actions…` | `ModuleRepository.actions/runAction` | تبويب الإجراءات | ONLINE | module_engine | IMPLEMENTED |
| المزامنة | `sync/{module}` | `SyncEngine` | سقوط خبيئة القوائم | حسب `sync_class` | sync_engine | IMPLEMENTED |
| البيت | `home` | `HomeRepository` | الرئيسية + مهامي | ONLINE | widget | IMPLEMENTED |
| البحث | `search` | `SearchRepository` | وجهة البحث | ONLINE | comm + widget | IMPLEMENTED |
| الإشعارات (٥) | `notifications…` | `NotificationRepository` | شاشة الإشعارات + شارات | ONLINE (مؤشر) | comm + widget | IMPLEMENTED |
| التعليقات (٩) | `comments…` (رد/تفاعل/تثبيت/حل/تعديل/حذف/إلى مهمة) | `CommentRepository` | تبويب تعليقات السجل | ONLINE | comm | IMPLEMENTED |
| DM (١٠) | `dm/threads…` | `DmRepository` | الرسائل | ONLINE | comm | IMPLEMENTED |
| الاعتمادات (٤) | `approvals…` | `ApprovalRepository` | طابور/تفصيل/حسم | ONLINE | comm | IMPLEMENTED |
| التفضيلات (٣) | `prefs[,/pin]` | `PrefsRepository` | حسابي (كتم/مثبتات) | ONLINE | مبني (مستودع) | IMPLEMENTED |
| الملفات (٨) | `files/…`, `attachments[,/{id}]` | `FileRepository` + `AttachmentsPanel` | تبويب المرفقات | ONLINE | comm + widget | IMPLEMENTED |
| الماسح | `identity/resolve/{q}` | `IdentityRepository` + الماسح | أيقونة الرأس | ONLINE | comm | IMPLEMENTED |
| التتبع (٣) | `tracking/…` | `TrackingRepository` + شاشة التتبع | حسابي ← التتبع | ONLINE (دفعات) | comm | IMPLEMENTED |
| تسجيل الدفع (٢) | `push/register,unregister` | `PushRegistrar` | تلقائي عند الدخول/الخروج | ONLINE | مبني (مستودع) | BLOCKED_EXTERNAL_CONFIG (لا اعتماد FCM/APNs — المزود الصفري صادق) |
| إدارة الدفع (٢) | `push/admin/status,test` | — | — | — | — | NOT_APPLICABLE (إدارة مالك — مركز المنصة ويب §98) |
| openapi.json | `openapi.json` | `contracts/mobile-openapi.json` | لقطة عقد + أداة تحديث | عامة | contract tests | IMPLEMENTED (لقطة) |
| تفعيل حساب العميل (٢) | `activation/{token}[,/complete]` | `ActivationRepository` + شاشة التفعيل | رابط عميق `/activate/{token}` (عام) | ONLINE (عامة) | client_experience | IMPLEMENTED |
| بوابة العميل (١٠) | `portal/home,engagements,projects[,/{id}],documents[,/{id}],invoices[,/{id}],conversations[,/{id}]` | `PortalRepository` + `ClientShell` وشاشات البوابة | قشرة حساب العميل كاملة | ONLINE (لا تخبئة — عالم حي) | client_experience + عزل القشرة | IMPLEMENTED |
| إدارة أعضاء العميل (٤) | `clients/{client}/members…` | `ClientMembersRepository` + شاشة الأعضاء | سجل وحدة clients ← «أعضاء العميل» | ONLINE (+ تصعيد بالغرض) | client_experience | IMPLEMENTED |
| يوم العمل والحضور (٣) | `attendance/today,check-in,check-out`, `work/today` | `WorkRepository` | مهامي ← يوم العمل | ONLINE (موقع بموافقة لكل تسجيل) | screens | IMPLEMENTED |
| التقارير (٢) | `reports…` | `WorkRepository` | يوم العمل ← التقارير | ONLINE | `work_screens_test` | IMPLEMENTED |
| المواعيد (٢) | `calendar`, `alerts` | `WorkRepository` | مهامي ← المواعيد | ONLINE | `work_screens_test` | IMPLEMENTED |
| عهدتي ووثائقي | `me/custody`, `me/documents[,/{id}/file]` | `WorkRepository` | حسابي/المجالات ← العهدة | ONLINE | `work_screens_test` | IMPLEMENTED |
| تسليم العهدة (٤) | `custody/{id}/…` | `RecordExtras` | إجراءات سجل الأصل | ONLINE + تصعيد | `live_and_ops_test` | IMPLEMENTED |
| قرار الإجازة (٢) | `leaves/{id}/decision,decide` | `RecordExtras` | إجراءات سجل الإجازة | ONLINE | screens | IMPLEMENTED |
| المالية (٥) | `fin/{id}/pay…`, `quotes/{id}/send,accept`, `purchases/{id}/receive` | `RecordExtras` | إجراءات السجل | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED |
| الجرد (٦) | `inventory/sessions…` | `InventoryRepository` | الماسح/المجالات ← الجرد | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED |
| القنوات والمجموعات | `conversations…`, `groups…` | `ChannelRepository` | الرسائل ← القنوات | ONLINE | `work_screens_test`, `live_and_ops_test` (الأدوار) | IMPLEMENTED (بلا مؤشر «يكتب الآن») |
| المحفوظات (٣) | `saved` | `ChannelRepository` | الرسائل ← المحفوظات | ONLINE | `live_and_ops_test` | IMPLEMENTED |
| بحث الرسائل | `search/messages` | `ChannelRepository` | البحث ← الرسائل | ONLINE | screens (الوجهة) | IMPLEMENTED |
| اسأل Hub (٦) | `ask…` | `AskRepository` | البحث ← اسأل | ONLINE | `live_and_ops_test`, `api_client_test` | IMPLEMENTED (`ask/stream`: المراحل حية، والرد كامل بعد التحقق من مصادره) |
| مراكز التشغيل (١٢) | `ops/…` | `OpsRepository` | المجالات ← مراكز التشغيل | ONLINE + تصعيد | `work_screens_test` (المسارات والأمن)، `live_and_ops_test` (النشاط والفريق والمؤشرات)، والباقي معاينة | IMPLEMENTED |
| طلبات دعم العميل (٤) | `portal/tickets…` | `PortalRepository` | بيت العميل ← طلبات الدعم | ONLINE | screens | IMPLEMENTED |
| الحضور الآني | `presence`, `…/typing` | — | — | — | — | NOT_APPLICABLE (يلزمه اتصال حي؛ الشاشة تحدّث كل ١٢ ثانية) |

## الحصيلة

- الخلفية v2.635.2: **162 نداءً على 143 مساراً**. اختبار
  `test/contract/` يقابل كل نداء حرفي في `lib/` بمساره في العقد.
- **بلا واجهة عمداً:** إدارة الدفع للمالك، الحضور الآني و«يكتب الآن» —
  وكلها متاحة في الويب.
- **BLOCKED_EXTERNAL_CONFIG:** تفعيل مزود الدفع الحقيقي (FCM/APNs).
- **فجوات العقد:** `docs/backend-change-requests.md`.
- «مبني + معاينة» يعني أن الشاشة رُسمت من بيانات خادم تجريبي وروجعت، بلا
  اختبار سلوك خاص بها بعد.
