/// القاعدة وحالاتها واحدة مع الويب (`tests/Fixtures/money/short-amounts.json`).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/features/ops/company_parts.dart';
import 'package:lynomia_hub_app/l10n/app_localizations.dart';

const _cases = [
  ('0', 3, '0.000'),
  ('-0.0004', 3, '0.000'),
  ('0.0005', 3, '0.001'),
  ('12.345', 2, '12.35'),
  ('999.9996', 3, '1,000.000'),
  ('1234.5', 0, '1,235'),
  ('9999.999', 3, '9,999.999'),
  ('9999.9996', 3, '10 ألف'),
  ('10000', 3, '10 ألف'),
  ('10000.001', 3, 'نحو 10 ألف'),
  ('12345.678', 3, 'نحو 12.35 ألف'),
  ('-12350', 3, '−12.35 ألف'),
  ('999994.999', 3, 'نحو 999.99 ألف'),
  ('999995', 3, 'نحو 1 مليون'),
  ('999999.9999', 3, '1 مليون'),
  ('1250000', 2, '1.25 مليون'),
  ('1999999', 3, 'نحو 2 مليون'),
  ('-1999999', 3, 'نحو −2 مليون'),
  ('23894999.999', 3, 'نحو 23.89 مليون'),
  ('999999999.999', 3, 'نحو 1 مليار'),
  ('1234567890123.456', 3, 'نحو 1,234.57 مليار'),
];

String _plain(String s) => s.replaceAll(RegExp('[\u2066\u2069]'), '');

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  for (final (raw, places, said) in _cases) {
    test('$raw بـ$places منازل: $said', () {
      expect(_plain(shortMoney(ar, raw, decimals: places)), said);
    });
  }

  test('الإنجليزية بكلماتها، والمنازل من العملة، وما ليس رقماً كما وصل', () {
    expect(_plain(shortMoney(en, '1999999', of: 'USD')), 'about 2 million');
    expect(_plain(shortMoney(en, '-12350.00', of: 'USD')), '−12.35 thousand');
    expect(_plain(shortMoney(ar, '9999.9996', of: 'د.ك')), '10 ألف');
    expect(_plain(shortMoney(ar, '9.5', of: 'ريال')), '9.5');
    expect(_plain(shortMoney(ar, '300.000')), '300.000');
    expect(shortMoney(ar, '•••'), '•••');
  });
}
