/// ما تتقاسمه صفحات الكتابة: ما كُتب لا يضيع برجوع، والحفظ في متناول الإبهام
/// ويعمل مرة واحدة حتى يعود الرد.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'context_x.dart';

/// رجوع عن صفحة كُتب فيها ولم تُحفظ يُسأل عنه أولاً.
class DraftGuard extends StatelessWidget {
  const DraftGuard({super.key, required this.dirty, required this.child});

  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        if (await lynConfirm(
              context,
              title: l.formDiscardTitle,
              body: l.formDiscardBody,
              action: l.formDiscard,
              cancel: l.formKeep,
              danger: true,
            ) &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: child,
    );
  }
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

/// حقول الصفحة كلها حية ولو خرجت من الشاشة: التركيز يصل إلى حقل فيه خطأ.
class WritingPage extends StatelessWidget {
  const WritingPage({super.key, required this.children, required this.save});

  final List<Widget> children;
  final Widget save;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xl),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kReadable),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
      save,
    ],
  );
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
