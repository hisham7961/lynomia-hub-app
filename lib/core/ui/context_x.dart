/// مختصرات السياق للشاشات: النصوص، الحاوية، والوقت المقروء.
library;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

import '../../app/di/app_scope.dart';
import '../../l10n/app_localizations.dart';

extension ContextX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this)!;
  AppContainer get hub => AppScope.of(this);
  String get _loc => Localizations.localeOf(this).toString();

  String day(DateTime d) => intl.DateFormat.MMMEd(_loc).format(d);
  String date(DateTime d) => intl.DateFormat.yMMMd(_loc).format(d);
  String month(DateTime d) => intl.DateFormat.yMMMM(_loc).format(d);
  String weekday(DateTime d) => intl.DateFormat.E(_loc).format(d);
  String clock(DateTime d) => intl.DateFormat.jm(_loc).format(d);

  /// «قبل ٥ د» ثم التاريخ بعد أسبوع.
  String ago(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return l.timeNow;
    if (diff.inMinutes < 60) return l.timeMinutes(diff.inMinutes);
    if (diff.inHours < 24) return l.timeHours(diff.inHours);
    if (diff.inDays < 7) return l.timeDays(diff.inDays);
    return date(d);
  }

  /// موعد بالأيام كما حسبه الخادم.
  String days(int d) => d == 0
      ? l.dueToday
      : d < 0
      ? l.daysLate(-d)
      : l.daysLeft(d);
}
