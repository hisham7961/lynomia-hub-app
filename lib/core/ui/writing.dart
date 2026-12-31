/// ما تتقاسمه صفحات الكتابة: ما كُتب لا يضيع برجوع، والحفظ في متناول الإبهام
/// ويعمل مرة واحدة حتى يعود الرد.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'async_view.dart';
import 'context_x.dart';

/// رجوع عن صفحة كُتب فيها ولم تُحفظ يُسأل عنه أولاً. وما أُرسل لا يُستعاد
/// بالخروج: من يخرج قبل رده يعرف أن نتيجته لن تُقال له.
class DraftGuard extends StatelessWidget {
  const DraftGuard({
    super.key,
    required this.dirty,
    this.saving = false,
    required this.child,
  });

  final bool dirty, saving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return PopScope(
      canPop: !dirty && !saving,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        if (await lynConfirm(
              context,
              title: saving ? l.formSavingTitle : l.formDiscardTitle,
              body: saving ? l.formSavingBody : l.formDiscardBody,
              action: saving ? l.formLeave : l.formDiscard,
              cancel: saving ? l.formWait : l.formKeep,
              danger: true,
            ) &&
            context.mounted) {
          closePage(context);
        }
      },
      child: child,
    );
  }
}

/// تُغلق صفحة [context] حين تكون الأعلى. وما فوقها، ورقةً كان أو صفحة، ليس لها:
/// يبقى حتى يغلقه صاحبه. وما أُغلق من قبل لا يُغلق غيره بدلاً منه.
void closePage(BuildContext context, [Object? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  Route<Object?>? top;
  final nav = Navigator.of(context)
    ..popUntil((r) {
      top = r;
      return true;
    });
  if (top == null || top == route) return nav.pop(result);
  top!.popped.then((_) {
    if (context.mounted) closePage(context, result);
  });
}

/// زر الحفظ تحت الصفحة، ثابت مهما طالت.
class SaveBar extends StatelessWidget {
  const SaveBar(
    this.label, {
    super.key,
    required this.saving,
    required this.onSave,
  });

  final String label;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.m),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: saving ? null : onSave,
            child: saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(label),
          ),
        ),
      ),
    ),
  );
}

/// صفحة كتابة: تقرأ الحال من الخادم أولاً، ثم حقولها وحفظها، أو [denied] لمن لا
/// يملكها. والحفظ في مكان الشريط السفلي، فرسالة الرفض فوقه لا عليه: من يعيد
/// المحاولة يجده.
class WritingPage<T> extends StatefulWidget {
  const WritingPage({
    super.key,
    required this.title,
    required this.load,
    this.onShown,
    required this.allowed,
    this.ready,
    required this.denied,
    required this.fields,
    required this.action,
    required this.dirty,
    required this.onSave,
  });

  final String title, denied, action;
  final Future<T> Function() load;

  /// قبل رسم ما وصل: قيم الحقول تبدأ منه.
  final ValueChanged<T>? onShown;
  final bool Function(T d) allowed;

  /// ما يُحفظ الآن: بغيره تبقى الحقول ويغيب الحفظ، والسبب بينها.
  final bool Function(T d)? ready;
  final List<Widget> Function(BuildContext context, T d) fields;
  final bool dirty;

  /// يُنتظر حتى يعود: لا حفظ ثانٍ ولا تعديل ولا خروج صامت قبله.
  final Future<void> Function(T d) onSave;

  @override
  State<WritingPage<T>> createState() => WritingPageState<T>();
}

class WritingPageState<T> extends State<WritingPage<T>> {
  final _view = GlobalKey<LoadViewState<T>>();
  T? _d;
  bool _saving = false;

  Future<void> _save(T d) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(d);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// الحال من جديد: ما كُتب يبقى، والحفظ يغيب إن سُحب الحق.
  Future<void> reload() async => _view.currentState?.reload();

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return DraftGuard(
      dirty: widget.dirty,
      saving: _saving,
      child: Scaffold(
        appBar: AppBar(title: BarTitle(widget.title)),
        bottomNavigationBar:
            d != null && widget.allowed(d) && (widget.ready?.call(d) ?? true)
            ? SaveBar(widget.action, saving: _saving, onSave: () => _save(d))
            : null,
        body: LoadView<T>(
          key: _view,
          load: widget.load,
          // ما يُحفظ هو المعروض: رد متأخر سقط لا يُحفظ منه شيء.
          onShown: (d) {
            if (d != null) widget.onShown?.call(d);
            setState(() => _d = d);
          },
          builder: (context, d, _) => widget.allowed(d)
              // حقولها كلها حية ولو خرجت من الشاشة: التركيز يصل إلى حقل فيه خطأ.
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    Gap.l,
                    Gap.s,
                    Gap.l,
                    Gap.xl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kReadable),
                      // ما أُرسل لا يُعدَّل وهو في الطريق: لا بلمس ولا بمفاتيح.
                      child: ExcludeFocus(
                        excluding: _saving,
                        child: AbsorbPointer(
                          absorbing: _saving,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: widget.fields(context, d),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : LynList(
                  children: [
                    Text(widget.denied, style: context.text.titleMedium),
                  ],
                ),
        ),
      ),
    );
  }
}

/// خطأ حقل لا يحمله بنفسه (زر تاريخ، ملف، مبدّل).
class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Text(
              text!,
              style: context.text.bodySmall!.copyWith(color: context.lyn.bad),
            ),
          ),
        );
}

/// يوم في حقل: لمسة تفتح التقويم، وما اختير يُمسح إن لم يكن لازماً.
class DayField extends StatelessWidget {
  const DayField(
    this.label, {
    super.key,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.hint,
    this.error,
    this.clearable = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime first, last;
  final String? hint, error;
  final bool clearable;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final at = value ?? now;
    final d = await showDatePicker(
      context: context,
      initialDate: at.isBefore(first)
          ? first
          : at.isAfter(last)
          ? last
          : at,
      firstDate: first,
      lastDate: last,
    );
    if (d != null) onChanged(d);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        helperMaxLines: 4,
        errorText: error,
        errorMaxLines: 4,
        suffixIcon: value == null || !clearable
            ? const Icon(LynIcons.calendarDays)
            : IconButton(
                tooltip: context.l.fieldClear,
                icon: const Icon(LynIcons.close, size: 18),
                onPressed: () => onChanged(null),
              ),
      ),
      child: value == null
          ? Text(
              context.l.fieldPickDate,
              style: context.text.bodyLarge!.copyWith(color: context.lyn.ink3),
            )
          : Text(context.date(value!)),
    ),
  );
}

/// أرقام لوحة المفاتيح العربية تصير لاتينية وهي تُكتب: بها يُحسب المبلغ ويُقرأ
/// الرمز، ومن كتب «٢٥٫٥» كتب رقماً صحيحاً.
final TextInputFormatter latinDigits = TextInputFormatter.withFunction(
  (_, now) => now.copyWith(
    text: now.text.replaceAllMapped(
      RegExp('[٠-٩۰-۹٫]'),
      (m) => switch (m[0]!.codeUnitAt(0)) {
        0x066B => '.',
        final c => '${c & 0xF}',
      },
    ),
  ),
);

/// عدد صحيح بلا إشارة، بهذا الطول على الأكثر.
List<TextInputFormatter> digits(int length) => [
  latinDigits,
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(length),
];
