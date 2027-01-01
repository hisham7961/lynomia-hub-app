# مصفوفة تغطية القدرات (§124)

المصدر: `contracts/mobile-capabilities.json` (٢٧٧ نداءً على ٢٥١ مساراً · خلفية v2.652.0). الحالة:
`IMPLEMENTED` مبنية ومختبرة · `NOT_APPLICABLE` ليست شاشة جوال بطبيعتها ·
`BLOCKED_EXTERNAL_CONFIG` تنتظر اعتماداً خارجياً فقط · `BACKEND_GAP` فجوة عقد.

| قدرة الخلفية | العقد | موضع التطبيق | مدخل الواجهة | سياسة الاتصال | الاختبارات | الحالة |
|---|---|---|---|---|---|---|
| دخول/MFA/تحديث/خروج/خروج شامل | `auth/login,mfa/verify,refresh,logout,logout-all` | `core/auth` | شاشة الدخول + حسابي | ONLINE | auth_flow + api_client | IMPLEMENTED (القفل البيومتري لم يُجرَّب على جهاز) |
| الدخول برمز استرداد | `auth/login` (`details.methods`), `auth/mfa/verify` | `RecoveryCode` + شاشة الدخول | «ليس معي الهاتف»، حين يعلن الخادم `recovery` | ONLINE (لا يُحفظ ولا يُسجَّل ولا يعاد إرساله) | `login_recovery_test` | IMPLEMENTED (الخادم يعلنه من v2.640.0، وكم بقي من الرموز من v2.650.0) |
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
| الموافقات (٦) | `approvals[/{id}·/{id}/approve·/reject·/take-back·/withdraw]` | `ApprovalRepository` | طابور/تفصيل/حسم وإعادة وسحب | ONLINE + تصعيد | `approvals_app_test` | IMPLEMENTED (يُرسل ما رآه صاحب القرار، وما تغيّر بعده لا يُعتمد) |
| التفضيلات (٣) | `prefs[,/pin]` | `PrefsRepository` | حسابي (كتم وقنوات كل نوع/مثبتات) وتثبيت السجل | ONLINE | `platform_app_test`, `reads_channels_test` | IMPLEMENTED |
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
| المالية (٥) | `fin/{id}/pay…`, `quotes/{id}/send,accept`, `purchases/{id}/receive` | `RecordExtras` | إجراءات السجل | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED («بلا حساب» وتنبيه الحساب الذي لا يظهر: حين يعيد الخادم `no_bank_id` و`document_bank_unlisted`، و`bank_hidden` لمن حُجب عنه الحساب) |
| الجرد (٦) | `inventory/sessions…` | `InventoryRepository` | الماسح/المجالات ← الجرد | ONLINE + تصعيد | `work_screens_test` | IMPLEMENTED |
| القنوات والمجموعات | `conversations…`, `groups…` | `ChannelRepository` | الرسائل ← القنوات | ONLINE | `work_screens_test`, `live_and_ops_test` (الأدوار)، `workflow_app_test` (توسيع مجموعة) | IMPLEMENTED (بلا مؤشر «يكتب الآن») |
| المحفوظات (٣) | `saved` | `ChannelRepository` | الرسائل ← المحفوظات | ONLINE | `live_and_ops_test` | IMPLEMENTED |
| بحث الرسائل | `search/messages` | `ChannelRepository` | البحث ← الرسائل | ONLINE | screens (الوجهة) | IMPLEMENTED |
| اسأل Hub (٦) | `ask…` | `AskRepository` | البحث ← اسأل | ONLINE | `live_and_ops_test`, `api_client_test` | IMPLEMENTED (`ask/stream`: المراحل حية، والرد كامل بعد التحقق من مصادره) |
| مراكز التشغيل (١٢) | `ops/…` | `OpsRepository` | المجالات ← مراكز التشغيل | ONLINE + تصعيد | `work_screens_test` (المسارات والأمن)، `live_and_ops_test` (النشاط والفريق والمؤشرات)، والباقي معاينة | IMPLEMENTED |
| مبيعات الشركة (٤) | `ops/sales[/evidence·/followup·/followup/reject]` | `OpsRepository.sales*` | المجالات ← مبيعات الشركة، والإشعار، واسأل Hub | ONLINE | `sales_app_test` | IMPLEMENTED |
| مبيعات الشركة، كل يوم | `ops/sales` ‏(`days` و`days_gap`) | `OpsRepository.sales` | داخل مبيعات الشركة، حين يرسلها الخادم | ONLINE | `v180_screens_test` |
| مقارنة الشركات | `ops/companies` | `OpsRepository.companies` | المجالات ← مقارنة الشركات (`access.companies`) | ONLINE | `v180_screens_test` |
| ملفات القرار (٢، قراءة) | `ops/decisions[/{id}]` | `OpsRepository.decision*` | المجالات ← ملفات القرار (`access.decisions`)، والكتابة على الويب | ONLINE | `v180_screens_test` |
| دفاتر الشركة (٥) | `ops/books[/statement/{kind}·/aging·/lines·/receipts]` | `OpsRepository.books*` | المجالات ← دفاتر الشركة، والإشعار، واسأل Hub | ONLINE | `company_app_test`, `statement_charts_test` | IMPLEMENTED (الرسوم تحت القوائم من `ops/reports/run/{kind}`) |
| ماذا سينفد ومتى (٤) | `ops/stock[/item·/followup·/followup/reject]` | `OpsRepository.stock*` | المجالات ← ماذا سينفد ومتى، والإشعار، واسأل Hub | ONLINE | `company_app_test` | IMPLEMENTED |
| عملاؤنا ومن نخسره (٤) | `ops/customers[/list·/followup·/followup/reject]` | `OpsRepository.customers*` | المجالات ← عملاؤنا ومن نخسره، والإشعار، واسأل Hub | ONLINE | `company_app_test` | IMPLEMENTED |
| الموظفون الرقميون (١٣) | `ops/workforce…` ومعها `terms`، `tasks`، `take`، `again`، `followup[/reject]` | `OpsRepository.workforce*` | المجالات ← الموظفون الرقميون، والإشعار، وسجل المهمة وقائمتها | ONLINE + تصعيد | `workforce_app_test`, `workforce_actions_test` | IMPLEMENTED (كتابة الشروط من الويب) |
| الخطط (٦) | `ops/plans[/{id}·/{id}/reviews·/{id}/reviews/{rid}·/{id}/versions/{number}·/{id}/difference]` | `OpsRepository.plan*` | المجالات ← الخطة الاستراتيجية، والإشعار | ONLINE | `plans_app_test`, `plan_versions_test` | IMPLEMENTED (قراءة ومراجعة؛ الكتابة والاعتماد من الويب) |
| الامتثال والالتزامات (٨) | `ops/compliance[/{module}/{id}·/{module}/{id}/evidence[/link·/{evidence}/withdraw]·/risks]`, `ops/{what}/followup[/reject]` | `OpsRepository.compliance/duty/attachEvidence/dutiesFollowUp` | المجالات ← الامتثال والالتزامات، والإشعار، وأعلى سجل الالتزام والتزام العقد والخطر والسياسة | ONLINE (الدليل بمفتاح ثابت) | `duties_app_test`, `duties_gaps_test` | IMPLEMENTED |
| خطط الاستمرارية (٣) | `ops/continuity[/{id}·/{id}/exercises]` | `OpsRepository.continuity*` | المجالات ← خطط الاستمرارية، والإشعار | ONLINE | `duties_app_test` | IMPLEMENTED (قراءة وتسجيل تمرين ومتابعة؛ الكتابة والاعتماد من الويب) |
| إلى أين نتجه (٣) | `ops/outlook[/followup·/followup/reject]` | `OpsRepository.outlook*` | المجالات ← إلى أين نتجه، والإشعار، واسأل Hub | ONLINE (التجربة تُقرأ ولا تُكتب) | `outlook_app_test` | IMPLEMENTED (حد النقد والميزانية وحفظ التجربة من الويب) |
| مركز التقارير (٣) | `ops/reports[/run/{key}·/saved]` | `OpsRepository.report*` | المجالات ← التقارير، والإشعار | ONLINE | `reports_center_test` | IMPLEMENTED (الحفظ والجدولة والتصدير من الويب) |
| الملف القانوني (١٨) | `ops/law`, `ops/law/entities…`, `ops/law/companies/{id}`, `ops/law/{of}/{id}/fact·log`, `ops/law/cases/{id}[/cost]`, `ops/law/acts/{id}`, `ops/law/letters/{id}`, `ops/law/papers/{of}/{id}` | `LawRepository` | المجالات ← الملف القانوني، وأعلى سجل الشركة والقضية والمحضر والمراسلة والوثيقة، وتبويب المرفقات، والإشعار | ONLINE (لا يُحفظ) + تصعيد | `law_app_test`, `v2652_sweep_test` | IMPLEMENTED |
| المصادر ومطابقتها (٢) | `ops/sources[/months]` | `OpsRepository.sources/sourceMonths` | المجالات ← المصادر ومطابقتها، والإشعار | ONLINE | `v2652_sweep_test` | IMPLEMENTED |
| تدقيق الدفاتر (٣) | `ops/books/audit[/{id}·/{id}/decision]` | `OpsRepository.booksAudit/booksFinding/decideFinding` | المجالات ← تدقيق الدفاتر، والإشعار | ONLINE | `law_app_test`, `v2652_sweep_test` | IMPLEMENTED |
| تصنيف الحسابات (٢) | `ops/books/kinds` | `OpsRepository.booksKinds/giveBooksKind` | المجالات ← تصنيف الحسابات | ONLINE | `v2652_sweep_test` | IMPLEMENTED |
| ما تغيّر (٤) | `ops/changes[/one·/followup·/followup/reject]` | `OpsRepository.changes*` | المجالات ← ما تغيّر، والإشعار | ONLINE | `v2652_sweep_test` | IMPLEMENTED |
| إقفال الفترات (٢) | `ops/closing` | `OpsRepository.closing/changeClosing` | المجالات ← إقفال الفترات | ONLINE + تصعيد | `law_app_test`, `v2652_sweep_test` | IMPLEMENTED |
| أسعار الصرف (١) | `ops/exchange-rates` | `OpsRepository.exchangeRates` | المجالات ← أسعار الصرف | ONLINE | `v2652_sweep_test` | IMPLEMENTED (قراءة؛ الكتابة من الويب) |
| من قرأ السجل | `{module}/{id}/reads` | `RecordExtrasRepository.reads` | قائمة السجل، حين يقول المخطط `reads` | ONLINE (لا يُحفظ) | `reads_channels_test` | IMPLEMENTED |
| أعطال التطبيق | `client-errors` | `core/telemetry/FaultReporter` | تلقائي بعد الدخول، ومعه عطل الإقلاع | ONLINE (لا يُحفظ ولا يُعاد) | `fault_reporter_test`, `boot_test` | IMPLEMENTED لأعطال Dart. ما يغلق التطبيق من النظام لا يُرسل: طلب العقد ١٤ |
| أعطال تغلق التطبيق | `client-errors` ‏(`native`) | `core/telemetry/NativeCrashReporter` | تلقائي عند الفتح التالي: أندرويد 11 فأحدث، وآيفون 15 فأحدث | ONLINE (الأثر في سجل النظام، ولا يُكتب) | `native_crashes_test`، بلا جهاز حقيقي |
| طلبات دعم العميل (٤) | `portal/tickets…` | `PortalRepository` | بيت العميل ← طلبات الدعم | ONLINE | screens | IMPLEMENTED |
| الحضور الآني | `presence`, `…/typing` | — | — | — | — | NOT_APPLICABLE (أُزيل بقرار موثق؛ يلزمه اتصال حي) |

## في الويب وحده بعد v1.6.0

لا شاشة لها هنا ولا زر يفتحها. وإشعارها يقول: «هذه الشاشة في Hub على الويب».

| القسم | اسم الشاشة في الإشعار | المسارات |
|---|---|---|
| السوق والمنافسون وصفحاتهم | `market`, `market_pages`, `rival` | `ops/strategy/market…` |
| أسواق جديدة | `markets`, `market_entry` | `ops/strategy/markets…` |
| حضورنا على الشبكة | `presence` | `ops/strategy/presence` |
| ما كسبناه من التحسين | `value`, `improvement` | `ops/strategy/value…` |
| سير العمل | `processes`, `process` | `ops/strategy/processes…` |
| الموصلات | `connect`, `connect_account`, `connect_source` | `ops/connect…` |
| مبيعات المتاجر | `store_sales` | `ops/store-sales` |
| مراجعة المصادر | `source_review` | `ops/source-review…` |
| الموجز | — | `ops/brief` |

**جديد في v2.659.0 ولا شاشة له هنا بعد:** تغيّر النصوص الرسمية وقواعد الكيان
(`ops/law/changes`, `ops/law/entities/{id}/rules`)، ومن الموظفين الرقميين: يومهم وتعلمهم
والطلب المقسوم وخططه والمراجعة المستقلة وآراؤهم وسحب التفويض (`ops/workforce/…`).

## الحصيلة

- الخلفية v2.652.0: **277 نداءً على 251 مساراً**. اختبار
  `test/contract/` يقابل كل نداء حرفي في `lib/` بمساره في العقد، وكل نداء في
  العقد إما مستعمل وإما في قائمة المتروك عمداً بسببه.
- **بلا واجهة عمداً:** إدارة الدفع للمالك، الحضور الآني و«يكتب الآن» —
  وكلها متاحة في الويب. و`ask` و`schema/modules` و`work/daily-report`
  و`openapi.json` و`files/attach` يغني عنها `ask/stream` و`schema` و`work/today?date=`
  ولقطة العقد والرفع المقطع.
- **BLOCKED_EXTERNAL_CONFIG:** تفعيل مزود الدفع الحقيقي (FCM/APNs).
- **فجوات العقد:** `docs/backend-change-requests.md`.
- «مبني + معاينة» يعني أن الشاشة رُسمت من بيانات خادم تجريبي وروجعت، بلا
  اختبار سلوك خاص بها بعد.
