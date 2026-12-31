# جرد الشاشات (§125)

| المسار | الغرض | اعتماد الخلفية | الصلاحية/القدرة | دون اتصال | الرابط العميق |
|---|---|---|---|---|---|
| `/launch` | بوابة الإقلاع الحتمية | `app-config` (+`bootstrap` عند جلسة) | عامة | حالات صريحة: انقطاع/صيانة/قفل/تحديث | يُنتظر ثم يعاد التوجيه |
| `/login` | دخول + MFA، وبرمز استرداد لمن أعلنه الخادم له | `auth/login`, `auth/mfa/verify` | عامة | رسالة شبكة صادقة | — |
| `/home` | الرئيسية | `home` | الجلسة | خطأ قابل للإعادة | عناصرها وجهات `{module,id}` |
| `/mywork` | مهامي: الدور عليك وأبواب اليوم | `ops/overview`, `home`, `dm/threads` | الجلسة | كالرئيسية | مداخل للاعتمادات/الإشعارات/الرسائل |
| `/domains`, `/domains/:key` | المجالات ← أقسام ← وجهات | `bootstrap.ia`/`navigation` | منطق خادمياً | من لقطة bootstrap | وجهات module ⇒ `/m/*` |
| `/search` | البحث الشامل | `search` | نتائج منطقية | يتطلب اتصالاً (لا بحث خبيئة كسلطة) | كل نتيجة ⇒ `/r/*` |
| `/account` | الهوية/السياق/الأمان/التفضيلات | `bootstrap`, `prefs` | الجلسة | يعرض اللقطة | — |
| `/account/sessions` | جلسات الجوال | `auth/sessions` | الجلسة | يتطلب اتصالاً | — |
| `/account/diagnostics` | تشخيص المطور | حالة محلية | **debug فقط** | يعمل | — |
| `/m/:module` | قائمة الوحدة العامة | `schema`, `{module}` | `can.v` (المحجوب 403/فارغ) | سقوط خبيئة بلافتة للوحدات القابلة | `/m/{module}` |
| `/m/:module/new` | إنشاء عام | `schema`, `POST {module}` | `can.a` (الزر يغيب بدونها) | يتطلب اتصالاً | — |
| `/r/:module/:id` | شاشة السجل العامة | `{module}/{id}`, `actions`, `comments` | خادمية لكل تبويب | يتطلب اتصالاً (404/403 صادقة) | **وجهة `/m/{module}/{id}` القانونية** |
| `/r/:module/:id/edit` | تعديل عام | `PUT/PATCH` + If-Match | `can.e` | يتطلب اتصالاً | — |
| `/notifications` | الإشعارات | `notifications*` | هوية خاصة | يتطلب اتصالاً | النقر يحل `target` ويلاحح |
| `/messages`, `/messages/:userId` | DM | `dm/*` | خصوصية الطرفين خادمياً | يتطلب اتصالاً | — |
| `/approvals`, `/approvals/:id` | الاعتمادات | `approvals*` | طابور المعتمد خادمياً | يتطلب اتصالاً | وجهة السجل الهدف |
| `/scanner` | الماسح | `identity/resolve/{q}` | إذن كاميرا عند الفتح | يتطلب اتصالاً للحل | يلاحح للكيان المحلول |
| `/tracking` | التتبع الميداني | `tracking/*` | موافقة لكل جلسة + إذن موقع | الدفعة نفسها تعاد بمفتاحها | — |
| `/pins` | المثبتات: فتح وإزالة | `prefs`, `prefs/pin` | الجلسة | يتطلب اتصالاً | كل مثبت ⇒ `/r/*` أو قائمته |
| `/workday`, `/reports` | الوردية وتقرير اليوم، وتقارير الفريق | `attendance/*`, `work/today`, `reports` | ملف موظف؛ المراجعة خادمية | يتطلب اتصالاً | — |
| `/agenda` | تقويم بكثافة الأيام + ما ينتهي قريباً | `calendar`, `alerts` | منطق خادمياً | يتطلب اتصالاً | كل موعد ⇒ `/r/*` |
| `/custody` | عهدتي ووثائقي والإقرار بالاستلام | `me/custody`, `me/documents` | ملف موظف | يتطلب اتصالاً | — |
| `/inventory`, `/inventory/:id` | جلسات الجرد والمسح | `inventory/*` | `can` من الخادم + تصعيد | يتطلب اتصالاً | — |
| `/channels`, `/channels/:id` | دليل القنوات وغرفها | `conversations*`, `groups*` | العضوية خادمية | يتطلب اتصالاً | وجهة نتيجة الرسائل |
| `/saved` | المحفوظات | `saved` | خاصة بصاحبها | يتطلب اتصالاً | — |
| `/ask` | اسأل Hub ومحادثاته | `ask*` | نطاق السائل خادمياً | يتطلب اتصالاً | مصادر الجواب ⇒ `/r/*` |
| `/ops/flows`, `integrations`, `security`, `kpis`, `team`, `activity` | مراكز التشغيل | `ops/*` | لكل مركز صلاحيته (403 صادقة) | يتطلب اتصالاً | — |
| `/ops/sales`, `/ops/sales/evidence` | مبيعات الشركة: ما الذي تغيّر، ومستنداته | `ops/sales*` | `access.sales`، والعميل لمن يرى اسمه | يتطلب اتصالاً | المهمة ⇒ `/r/tasks/*` |
| `/ops/books` | هل ربحنا، وما لنا وما علينا، والنقد | `ops/books` | `access.books`، والأسماء لمن يراها | يتطلب اتصالاً | كل رقم ⇒ دليله |
| `/ops/books/statement/:kind` | القائمة سطراً سطراً، ورسومها تحتها | `ops/books/statement/{kind}`, `ops/reports/run/{kind}` | كذلك | يتطلب اتصالاً | السطر ⇒ `lines` |
| `/ops/books/aging` | الذمم وأعمارها، ثم مستنداتها | `ops/books/aging` | كذلك | يتطلب اتصالاً | الطرف ⇒ مستنداته |
| `/ops/books/lines`, `/ops/books/receipts` | القيود والدفعات خلف الرقم | `ops/books/lines`, `receipts` | كذلك | يتطلب اتصالاً | — |
| `/ops/books/audit`, `/ops/books/audit/:id` | ملاحظات التدقيق، والقرار فيها | `ops/books/audit…` | `access.books_audit` | يتطلب اتصالاً | الملاحظة ⇒ مستندها |
| `/ops/books/kinds` | تصنيف حسابات المصروف والإيراد | `ops/books/kinds` | `access.books_kinds` | يتطلب اتصالاً | — |
| `/ops/sources`, `/ops/sources/months` | هل اكتمل الاستيراد وهل يطابق أودو | `ops/sources…` | `access.sources` | يتطلب اتصالاً | المصدر ⇒ شهوره |
| `/ops/changes`, `/ops/changes/one` | ما تغيّر ويستحق نظرة | `ops/changes…` | `access.changes` | يتطلب اتصالاً | الملاحظة ⇒ بنودها |
| `/ops/closing` | إقفال الفترات | `ops/closing` | `access.closing` | يتطلب اتصالاً | — |
| `/ops/exchange-rates` | أسعار الصرف المسجلة | `ops/exchange-rates` | `access.exchange_rates` | يتطلب اتصالاً | — |
| `/ops/law` | المواعيد القريبة والكيانات | `ops/law` | `access.law` | يتطلب اتصالاً | الموعد ⇒ سجله، والكيان ⇒ ملفه |
| `/ops/law/entities/:id` وما تحته | ملف الكيان، وكتابته، ومن يفتحه، وسجله | `ops/law/entities/{id}…` | `may` في الرد | يتطلب اتصالاً | الحقيقة ⇒ نموذجها ومصدرها |
| `/ops/law/companies/:id` وما تحته | ملف الشركة وكيانها | `ops/law/companies/{id}…` | كذلك | يتطلب اتصالاً | الكيان ⇒ ملفه |
| `/ops/law/cases/:id/cost`, `/ops/law/acts/:id/pay` | كلفة القضية، ودفعة الأرباح | `ops/law/cases/{id}/cost`, `ops/law/acts/{id}` | كذلك | يتطلب اتصالاً | — |
| `/ops/law/papers/:of/:id` | السرية المهنية للورقة | `ops/law/papers/{of}/{id}` | إذن الخادم | يتطلب اتصالاً | الملف نفسه في مكان آخر |
| `/ops/stock`, `/ops/stock/item` | ماذا سينفد ومتى، ثم حساب الصنف | `ops/stock*` | `access.stock` | يتطلب اتصالاً | المهمة ⇒ `/r/tasks/*` |
| `/ops/customers`, `/ops/customers/list` | من توقف، والشرائح، والاشتراكات، وسبب القائمة المجهولة | `ops/customers*` | `access.customers`، والقوائم لمن يرى الأسماء | يتطلب اتصالاً | العميل ⇒ أوامره في `ops/sales/evidence` |
| `/ops/workforce`, `/ops/workforce/:id` | الموظفون الرقميون: ما ينتظر إنساناً، والإيقاف ورفعه، وشروط كل منهم وعمله | `ops/workforce*` | `access.workforce`، و`can` لكل موظف وإيقاف | يتطلب اتصالاً | المهمة ⇒ `/ops/workforce/tasks/*` |
| `/ops/workforce/tasks/:task` | عمل الموظف الرقمي في مهمة: مسودته ومصادرها، وقبولها أو إعادتها | `ops/workforce/tasks/{task}`, `runs/*` | `can_decide` و`can_return` | يتطلب اتصالاً | المهمة ⇒ `/r/tasks/*` |
| `/ops/plans`, `/ops/plans/:id` | الخطة الاستراتيجية: أين نحن منها، وما تأخر ولماذا | `ops/plans*` | `access.plans`، وما لا يُقرأ سجله بلا اسم ولا رقم | يتطلب اتصالاً | `screen: plan` |
| `/ops/plans/:id/review`, `/ops/plans/:id/reviews/:review` | تسجيل مراجعة اليوم، وقراءة مراجعة سابقة | `ops/plans/{id}/reviews*` | `review` من الخادم | يتطلب اتصالاً؛ ما كُتب يبقى | القرار ⇒ `/r/decisions/*` |
| `/ops/compliance`, `/ops/compliance/:module/:id` | الالتزامات والمخاطر بحكم الخادم، وأدلة كل سجل | `ops/compliance*` | `access.compliance`، والأقسام من `sections` | يتطلب اتصالاً | `screen: compliance` |
| `/ops/compliance/:module/:id/evidence` | إسناد ملف دليلاً بتاريخه | `…/evidence` (multipart) | `can_attach`، والموعد لمن له `can_move_due` | يتطلب اتصالاً؛ ما كُتب يبقى | — |
| `/ops/continuity`, `/ops/continuity/:id` | خطط الاستمرارية وتمارينها | `ops/continuity*` | `access.continuity` | يتطلب اتصالاً | `screen: compliance` بقسم `plans` |
| `/ops/continuity/:id/exercise` | تسجيل نتيجة تمرين، ومهمة لما كشفه | `…/exercises` | `can_record` و`can_open_task` | يتطلب اتصالاً؛ ما كُتب يبقى | المهمة ⇒ `/r/tasks/*` |
| `/ops/plans/:id/versions/:number`, `/ops/plans/:id/difference` | نسخة من الخطة كما كُتبت، والفرق بين نسختين | `ops/plans/{id}/versions`, `difference` | `can_open` و`has_difference` | يتطلب اتصالاً | — |
| `/ops/compliance/:module/:id/link` | ربط سجل دليلاً | `…/evidence/link` | `linkable` | يتطلب اتصالاً؛ ما كُتب يبقى | — |
| `/ops/outlook` | إلى أين نتجه: المبيعات والنقد، وماذا لو | `ops/outlook*` | `access.outlook`، والنقد لمن يراه | يتطلب اتصالاً | `screen: outlook` |
| `/ops/reports`, `/ops/reports/run/:key` | مركز التقارير، والتقرير بسؤاله | `ops/reports*` | ما يتيحه الخادم لكل تقرير | يتطلب اتصالاً | `screen: report` |
| `/portal/tickets`, `/portal/tickets/:id` | طلبات دعم العميل | `portal/tickets*` | حساب عميل | يتطلب اتصالاً | — |
