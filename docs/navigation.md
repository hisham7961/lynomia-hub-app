# الملاحة ومعمارية المعلومات (§15–§18 §49)

## الخريطة النهائية

```text
/launch                 بوابة الإقلاع (صيانة/قفل/تحديث/قفل بيومتري/انقطاع)
/login                  الدخول + MFA
الغلاف (٥ وجهات سفلية):
  /home                 الرئيسية (GET home)
  /mywork               مهامي (الدور عليك + أبواب: اعتمادات/يوم العمل/المواعيد/الرسائل)
  /domains  /domains/:k المجالات (شجرة IA الخادمية) ← أقسام ← وجهات
  /search               البحث الشامل
  /account              حسابي (+ /sessions /diagnostics)
فوق الغلاف:
  /m/:module            قائمة الوحدة العامة   /m/:module/new إنشاء
  /r/:module/:id        شاشة السجل العامة     /r/:module/:id/edit تعديل
  /notifications  /messages(/:userId)  /approvals(/:id)  /scanner  /tracking
  /workday /reports /agenda /custody /inventory(/:id)
  /channels(/:id) /saved /ask
  /ops/{flows,integrations,security,kpis,team,activity}
  /ops/sales(/evidence)
  /ops/books(/statement/:kind | /aging | /lines | /receipts | /kinds | /audit(/:id))
  /ops/sources(/months)، /ops/changes(/one)، /ops/closing، /ops/exchange-rates
  /ops/law(/new | /entities/:id(/edit | /access | /give | /fact | /log) | /companies/:id(/fact | /log) | /cases/:id/cost | /acts/:id/pay | /papers/:of/:id)
  /ops/stock(/item)  /ops/customers(/list)
  /ops/workforce(/:id | /tasks/:task)
  /ops/plans(/:id(/review | /reviews/:review))
  /ops/compliance(/:module/:id(/evidence))  /ops/continuity(/:id(/exercise))
قشرة العميل: /portal … /portal/tickets(/:id)
```

- **لا نسخ للشريط الجانبي:** خمس وجهات، والإشعارات/الرسائل/الماسح أيقونات رأس
  بشارات (§16).
- **التنقل من الخادم (§18):** الشجرة من `bootstrap.ia`/`GET navigation`
  منطقة سلفاً — لا قائمة 80 وحدة يدوية، والوجهة `web-only` تفتح متصفحاً.
- **الروابط العميقة (§76):** `/m/{module}/{id}[/{action}]` و`/app/*` (تطوى إلى
  `/m/*`) — من إشعار أو دفع أو رابط عالمي، بارداً وحياً (app_links) — تنتهي
  بشاشة السجل العامة؛ وما فُتح قبل الدخول يُتبع بعده؛ إعادة توجيه المصادقة تحفظ الأمان (الشاشة تجلب من الخادم
  فتخضع لتخويله §140).
- **Universal/App Links (§77):** الخادم يخدم `/.well-known/*` من إعداداته؛
  الربط NOT_CONFIGURED حتى تصدر المعرفات النهائية (docs/release-checklist.md).
