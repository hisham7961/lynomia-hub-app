/// لا سر يبلغ السجل (§85) — حتى في التطوير.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/security/redacting_logger.dart';

void main() {
  test('رموز الجلسة وBearer تطمس من النص الحر', () {
    final lines = <String>[];
    final log = RedactingLogger(sink: lines.add);
    log.info('token=lyma_abc123 refresh=lymr_xyz Bearer secret-value');
    expect(lines.single.contains('lyma_abc123'), isFalse);
    expect(lines.single.contains('lymr_xyz'), isFalse);
    expect(lines.single.contains('secret-value'), isFalse);
  });

  test('رمز الاسترداد يُطمس حيث ورد، والتاريخ والمعرّف يبقيان', () {
    final lines = <String>[];
    RedactingLogger(sink: lines.add)
      ..info('code K7M2Q-9XHTB rejected')
      ..info('GET tasks/2c40a882-e68c-47fb-bdb3-d898ed0692fb?on=2026-12-30');
    expect(lines.first, isNot(contains('K7M2Q')));
    expect(lines.first, isNot(contains('9XHTB')));
    expect(lines.last, contains('2c40a882-e68c-47fb-bdb3-d898ed0692fb'));
    expect(lines.last, contains('2026-12-30'));
  });

  test('المفاتيح الحساسة تطمس من الخرائط', () {
    final out = RedactingLogger.redactMap({
      'password': 'p@ss',
      'access_token': 'lyma_x',
      'refresh_token': 'lymr_x',
      'code': '123456',
      'Authorization': 'Bearer x',
      'safe': 'يبقى',
    });
    expect(out['password'], '‹محجوب›');
    expect(out['access_token'], '‹محجوب›');
    expect(out['refresh_token'], '‹محجوب›');
    expect(out['code'], '‹محجوب›');
    expect(out['Authorization'], '‹محجوب›');
    expect(out['safe'], 'يبقى');
  });
}
