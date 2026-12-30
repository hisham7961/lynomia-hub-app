# 16 · إصدار Android

> الحالة: **NOT_CONFIGURED** — لا مفتاح توقيع ولا حساب Play Console في
> المستودع.

قائمة ما يلزم قبل الإطلاق:

1. **معرفات:** `applicationId` حقيقي عبر `LYNOMIA_ANDROID_APP_ID` —
   `docs/OWNER_SETUP.md` §٤.
2. **التوقيع:** keystore خارج المستودع (`docs/OWNER_SETUP.md` §٥)؛ بلا مفتاح يفشل
   البناء ولا يُوقَّع بـdebug.
3. **الدفع:** مشروع Firebase/FCM (project id + حساب خدمة) — ثم إعدادات
   الخادم والتحقق عبر `GET push/admin/status`.
4. **App Links:** بصمة SHA-256 للتوقيع في إعدادات الخادم ليخدم
   `assetlinks.json` مضبوطة.
5. **بوابة الإصدار:** `mobile.min_version_android`/`latest` + رابط المتجر.
6. البناء: `flutter build appbundle --release --dart-define=API_BASE_URL=…`.
7. مراجعة `17-production-checklist.md` كاملة قبل الرفع.
