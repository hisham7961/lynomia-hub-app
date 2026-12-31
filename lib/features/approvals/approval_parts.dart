/// ما تتقاسمه قائمة الطلبات وورقة الطلب.
library;

import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import '../modules/record_view.dart' show cash;
import 'approval_repository.dart';

/// المبلغ وعملته كما بُثّا: مئات الدينار بخاناتها.
String? approvalMoney(ApprovalCard a) => a.amount == null
    ? null
    : '${cash(a.amount!, a.currency)} ${a.currency ?? ''}'.trim();

/// أيام من اليوم إلى موعد خادمي، أو null بلا موعد.
int? daysTo(String? due) {
  final d = DateTime.tryParse(due ?? '');
  return d == null
      ? null
      : DateUtils.dateOnly(d)
            .difference(DateUtils.dateOnly(DateTime.now()))
            .inDays;
}

/// سطر صغير بأيقونته: عند من الدور، متى تنتهي المهلة، ولماذا لا يُكتب الحقل.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {super.key, this.tone = Tone.neutral});

  final IconData icon;
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final color = tone == Tone.neutral
        ? context.lyn.inkSoft
        : context.lyn.fg(tone);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: context.text.bodySmall)),
        ],
      ),
    );
  }
}
