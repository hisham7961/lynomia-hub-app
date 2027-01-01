/// فتح شاشات المراكز على ردود خادم فعلية من `test/fixtures/ops`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/app.dart';

import '../widget/screens_test.dart' show openAt;
import 'fakes.dart';

http.Response fx(String name, [int status = 200]) => http.Response.bytes(
  File('test/fixtures/ops/$name.json').readAsBytesSync(),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> fxData(String name) =>
    (jsonDecode(File('test/fixtures/ops/$name.json').readAsStringSync())
            as Map<String, dynamic>)['data']
        as Map<String, dynamic>;

List<Map<String, dynamic>> fxDataList(String name) => [
  ...((jsonDecode(File('test/fixtures/ops/$name.json').readAsStringSync())
              as Map<String, dynamic>)['data']
          as List)
      .cast<Map<String, dynamic>>(),
];

Finder has(String s) => find.textContaining(s);

Future<void> tapOn(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

/// سحب القائمة للتحديث، كما يفعله صاحب الهاتف.
Future<void> pullToRefresh(WidgetTester tester) async {
  unawaited(
    tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator).last)
        .show(),
  );
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void goBack(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();

/// القائمة تبني ما يظهر وحده: شاشة طويلة تكفي أطولها.
Future<TestHarness> openOps(
  WidgetTester tester,
  String path,
  Map<String, String> answers, {
  void Function(ScriptedHttpClient t)? wire,
  TestHarness? harness,
}) async {
  final h = await openAt(
    tester,
    path,
    harness: harness,
    wire: (t) {
      for (final e in answers.entries) {
        t.on('GET ${e.key}', (_) => fx(e.value));
      }
      wire?.call(t);
    },
  );
  tester.view.physicalSize = const ui.Size(420, 5200);
  await tester.pumpAndSettle();
  return h;
}

/// عرض [width] بنص 1.3، وبلغة [locale]: لا فيض ولا استثناء.
Future<void> squeeze(
  WidgetTester tester, {
  double width = 320,
  String locale = 'ar',
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  (tester.state(find.byType(LynomiaApp)) as dynamic).applyLocale(
    Locale(locale),
  );
  tester.view.physicalSize = ui.Size(width, 7000);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  // عنوان الشاشة يصغر ولا يُقطع.
  final bars = find.byType(AppBar);
  if (bars.evaluate().isEmpty) return;
  final title = find.descendant(of: bars.last, matching: find.byType(Text));
  expect(uncut(tester, title.first), isTrue);
}

/// سطر يظهر كله: لا نقاط بعده ولا حرف خارج مكانه.
bool uncut(WidgetTester tester, Finder text) {
  final p = tester.renderObject<RenderParagraph>(text);
  return p.getMaxIntrinsicWidth(double.infinity) <= p.size.width + 0.5;
}

/// الطلب بلا شبكة حتى تعود ([down] يعيد `false`).
ScriptHandler flaky(String name, bool Function() down) => (r) {
  if (down()) throw http.ClientException('انقطع', r.url);
  return fx(name);
};
