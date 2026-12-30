# قائمة فحص الإطلاق (§145 — الإعداد الخارجي المتبقي)

كلها **خارجية** — البنية جاهزة والتطبيق يترجم ويعمل بدونها بحالات صادقة.

## معرفات المتاجر (REPLACE_BEFORE_STORE_RELEASE — `lib/core/config/app_identifiers.dart`)

الخطوات بالتفصيل: `docs/OWNER_SETUP.md`.

- [ ] Apple Bundle ID النهائي + Apple Team ID + شهادات/بروفايلات التوقيع
- [ ] Android applicationId النهائي + مفتاح توقيع الإصدار (keystore) — واستخراج
      بصمات SHA-256
- [ ] تمرير المعرفات من خارج المستودع (`LYNOMIA_ANDROID_APP_ID`،
      `ios/Flutter/AppIdentity.local.xcconfig`) — لا تحرير للشيفرة
- [x] إصدار بلا مفتاح يفشل ولا يُوقَّع بـdebug (خطوة في CI)
- [x] أيقونة من علامة التطبيق (`tool/generate_brand_assets.py`)
- [ ] اعتماد المالك لشكل الأيقونة، وفحص قصّها على أجهزة حقيقية
- [ ] App Store ID + روابط المتجرين ⇒ `setting('mobile.store_url_*')`

## الدفع

- [ ] مشروع Firebase (`project_id`) + اعتماد حساب الخدمة ⇒ إعدادات الخادم
      (`mobile.push_driver=fcm`…) — تحقق `GET push/admin/status` = configured
- [x] مزود العميل (`FcmPushProvider`) بخيارات `dart-define`
- [ ] قيم `FIREBASE_*` ومفتاح APNs في Firebase — **لا يلتزمان بالمستودع**
- [ ] إشعار تجريبي على جهاز Android وجهاز iOS: المقدمة والخلفية والمغلق
- [ ] (اختياري) منفذ APNs مباشر خادمياً — غير مبني بعد (موثق خادمياً)

## الروابط العالمية

- [ ] النطاق المصرح ⇒ `hub.mobile.deep_links.host`
- [ ] `mobile.dl_apple_team_id` + `dl_apple_bundle_id`
- [ ] `mobile.dl_android_package` + `dl_android_fingerprints`
- [ ] تحقق `/.well-known/*` ترويسة `X-Deep-Links-Status: CONFIGURED`
- [x] associated domains وintent-filter autoVerify بنطاق يُمرَّر وقت البناء
- [ ] تحقق على جهاز: الرابط يفتح التطبيق لا المتصفح

## بوابة الإصدار والدعم

- [ ] `mobile.min_version_*` / `latest_version_*` / `force_update` عند الحاجة
- [ ] `mobile.support_url`

## قرارات نشر Android

- [x] `allowBackup=false` و`dataExtractionRules` تستثني كل شيء (docs/security.md)
- [ ] القفل البيومتري على جهاز حقيقي (`MainActivity` صارت `FlutterFragmentActivity`)
- [ ] مراجعة أذونات AndroidManifest النهائية (كاميرا/موقع/إشعارات فقط §88)

## القطع النهائي

- [ ] `flutter analyze` + `flutter test` + بناء الإصدارين موقعين
- [ ] `tool/update_contracts.sh` على HEAD الخلفية النهائي + اختبارات العقد خضراء
