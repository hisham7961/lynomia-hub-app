/// رد محفوظ بعد تغير الحساب: `id` و`ok` و`request_id` و`code` وحدها. لا يُدَّعى
/// منه ما لم يقله، ويُقرأ الحال من جديد.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/design/shapes.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';
import 'screens_test.dart' show openAt;

http.Response _kept(int status, [Map<String, dynamic> more = const {}]) =>
    http.Response(
      jsonEncode({'ok': true, 'request_id': 'r1', ...more}),
      status,
      headers: {'content-type': 'application/json'},
    );

void main() {
  test('202 برمزه وحده: ينتظر الموافقة، ولا يُقال «تم»', () async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.seedSession();
    h.transport.on(
      'POST fin/f1/pay',
      (_) => _kept(202, {'id': 'f1', 'code': 'APPROVAL_REQUIRED'}),
    );
    await expectLater(
      h.container.api.sendOnce('POST', 'fin/f1/pay', body: {}),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiErrorCode.approvalRequired,
        ),
      ),
    );
  });

  testWidgets('اعتماد بلا رمز: لا ختم حتى تقوله القراءة', (tester) async {
    final h = await openOps(
      tester,
      '/approvals/a1',
      {'approvals/a1': 'approval_plain'},
      wire: (t) =>
          t.on('POST approvals/a1/approve', (_) => _kept(200, {'id': 'a1'})),
    );
    final before = h.transport.sent('GET approvals/a1').length;
    await tapOn(tester, find.widgetWithText(FilledButton, 'اعتماد'));
    expect(h.transport.sent('GET approvals/a1').length, before + 1);
    expect(find.byType(Stamp), findsNothing);
  });

  testWidgets('طلب دعم بلا رقمه: تُقرأ القائمة ولا تُفتح صفحة فارغة', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/portal/tickets',
      client: true,
      wire: (t) => t
        ..onData('GET portal/tickets', {
          'tickets': <dynamic>[],
          'priorities': ['عادية'],
        })
        ..on('POST portal/tickets', (_) => _kept(201)),
    );
    await tester.tap(find.text('طلب جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'الدفع');
    await tester.enterText(find.byType(TextFormField).at(1), 'تفاصيل');
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(h.transport.sent('GET portal/tickets'), hasLength(2));
    expect(find.text('طلب جديد'), findsOneWidget);
  });
}
