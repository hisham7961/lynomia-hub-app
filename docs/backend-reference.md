# مرجع الواجهة الخلفية (مقروء فقط)

| البند | القيمة |
|---|---|
| المستودع | `hisham7961/lynomia-hub` |
| الفرع المرجعي | `claude/peaceful-pasteur-s4n3ne` |
| SHA الدقيق | `266d74ff243a428ea8b753888d7e6f805cce34c2` |
| المصدر الحي لهذه القيم | `contracts/backend-source.json` |
| نسخة الخلفية | 2.650.0 |
| نسخة عقد الجوال | `1` (`X-API-Version: 1`) |
| نسخة المخطط وقت اللقطة | `c4b44955649c` |
| السطح | `/api/mobile/v1` حصراً — ٢٤٥ نداءً على ٢٢٥ مساراً |

## الوثائق المقروءة بالكامل

- `docs/mobile-readiness/00…10 + FINAL_REPORT + mobile-capabilities.json`
- `docs/information-architecture/` (خاصة 03/05/06)
- `docs/mobile-platform-center/` (فهم تشغيلي — **ليس** شاشة في هذا التطبيق §98)
- المتحكمات الفعلية: `MobileAuthController`, `MobileContextController`,
  `MobileWorkController`, `MobileCommController`, `MobileResourceController`,
  `MobileSyncController`, `MobileFileController`, `MobilePushController`

## قواعد الاستهلاك الحاكمة

- الخادم يخوّل؛ التطبيق غير موثوق — لا قرار صلاحية على حالة محلية (§4).
- الترويسات سياق/تليمتري تضيّق ولا توسّع أبداً.
- التفريع على `code` الآلي لا نص الرسالة.
- `sync_class` خادمي يطاع ولا يتجاوز محلياً.
- النقص التعاقدي يوثق في `docs/backend-change-requests.md` — لا يُعدل Laravel من هنا.
