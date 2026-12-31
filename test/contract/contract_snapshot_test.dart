/// اختبارات العقد (§123) — افتراضات التطبيق ضد لقطات contracts/ الملتزمة.
/// انحراف اللقطة عن حاجة التطبيق يفشل هنا بوضوح.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';

Map<String, dynamic> _loadJson(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, dynamic>();

void main() {
  final caps = _loadJson('contracts/mobile-capabilities.json');
  final openapi = _loadJson('contracts/mobile-openapi.json');
  final source = _loadJson('contracts/backend-source.json');

  Set<String> endpointsOf(String area) {
    final a = ((caps['areas'] as Map)[area] as Map?)?.cast<String, dynamic>();
    expect(a, isNotNull, reason: 'المجال $area غائب عن سجل القدرات');
    return (a!['endpoints'] as List)
        .whereType<Map>()
        .map((e) => '${e['method']} ${e['path']}')
        .toSet();
  }

  test('مصدر العقد موثق: مستودع/فرع/SHA/نسخة (§12)', () {
    expect(source['backend_repository'], 'hisham7961/lynomia-hub');
    expect(source['backend_commit_sha'], matches(RegExp(r'^[0-9a-f]{40}$')));
    expect(source['mobile_api_version'], '1');
    expect(source['backend_ref'], isNotEmpty);
  });

  test('نسخة العقد 1 ومساحة الاسم /api/mobile/v1 (§5)', () {
    expect(caps['mobile_api_version'], '1');
    expect(caps['namespace'], '/api/mobile/v1');
    expect(openapi['info']['version'], '1');
  });

  test('مسارات المصادقة الحرجة موجودة (§123)', () {
    final auth = endpointsOf('auth');
    expect(
      auth,
      containsAll([
        'POST /api/mobile/v1/auth/login',
        'POST /api/mobile/v1/auth/mfa/verify',
        'POST /api/mobile/v1/auth/refresh',
        'POST /api/mobile/v1/auth/logout',
        'POST /api/mobile/v1/auth/logout-all',
        'GET /api/mobile/v1/auth/sessions',
        'DELETE /api/mobile/v1/auth/sessions/{id}',
        'POST /api/mobile/v1/auth/step-up',
        'GET /api/mobile/v1/app-config',
      ]),
    );
  });

  test('السياق والإقلاع والمخطط والتنقل موجودة', () {
    expect(
      endpointsOf('context'),
      containsAll([
        'GET /api/mobile/v1/bootstrap',
        'GET /api/mobile/v1/context',
        'GET /api/mobile/v1/navigation',
      ]),
    );
    expect(
      endpointsOf('schema'),
      containsAll([
        'GET /api/mobile/v1/schema',
        'GET /api/mobile/v1/schema/modules',
      ]),
    );
  });

  test('CRUD العام والإجراءات والمزامنة موجودة (§123)', () {
    expect(endpointsOf('crud'), hasLength(8));
    expect(
      endpointsOf('actions'),
      containsAll([
        'GET /api/mobile/v1/{module}/{id}/actions',
        'POST /api/mobile/v1/{module}/{id}/actions/{action}',
      ]),
    );
    expect(endpointsOf('sync'), contains('GET /api/mobile/v1/sync/{module}'));
  });

  test('التعاون: إشعارات/تعليقات/DM/اعتمادات/بحث/بيت', () {
    expect(endpointsOf('notifications'), hasLength(6));
    expect(endpointsOf('comments'), hasLength(9));
    expect(endpointsOf('dm'), hasLength(10));
    expect(endpointsOf('approvals'), hasLength(6));
    expect(endpointsOf('search'), contains('GET /api/mobile/v1/search'));
    expect(endpointsOf('home'), contains('GET /api/mobile/v1/home'));
  });

  test('الملفات والماسح والتتبع والدفع', () {
    expect(endpointsOf('files'), hasLength(8));
    expect(
      endpointsOf('scanner'),
      contains('GET /api/mobile/v1/identity/resolve/{q}'),
    );
    expect(endpointsOf('tracking'), hasLength(3));
    expect(
      endpointsOf('push'),
      containsAll([
        'POST /api/mobile/v1/push/register',
        'POST /api/mobile/v1/push/unregister',
      ]),
    );
  });

  test('أكواد الخطأ التي يفرع عليها التطبيق كلها معلنة في العقد (§31)', () {
    final declared = {
      ...((caps['error_codes'] as Map)['reused'] as List).cast<String>(),
      ...((caps['error_codes'] as Map)['mobile_added'] as List).cast<String>(),
    };
    for (final code in ApiErrorCode.values) {
      if (code == ApiErrorCode.unknown) continue;
      expect(
        declared,
        contains(code.wire),
        reason: 'الكود ${code.wire} غير معلن في سجل القدرات — انحراف عقد',
      );
    }
  });

  test('أصناف المزامنة التي يعرفها المحرك مطابقة للعقد (§61)', () {
    final classes = ((caps['sync'] as Map)['classes'] as List)
        .cast<String>()
        .toSet();
    expect(classes, {
      'CACHEABLE_INCREMENTAL',
      'CACHEABLE_READ_ONLY',
      'ONLINE_ONLY',
      'SENSITIVE_NO_PERSIST',
      'NOT_APPLICABLE',
    });
    expect((caps['sync'] as Map)['default_class'], 'ONLINE_ONLY');
  });

  test('الوحدات الحساسة معلنة SENSITIVE_NO_PERSIST (§62)', () {
    final modules = ((caps['sync'] as Map)['modules'] as Map)
        .cast<String, dynamic>();
    for (final m in ['phones', 'carriers', 'vault']) {
      expect(modules[m], 'SENSITIVE_NO_PERSIST');
    }
    expect(modules['users'], 'NOT_APPLICABLE');
  });

  test('عقد الرابط العميق: /m/* قانوني و{module,id,action} (§76)', () {
    final dl = (caps['deep_link'] as Map).cast<String, dynamic>();
    expect(
      (dl['universal_link_encoding'] as Map)['path_template'],
      '/m/{module}/{id}',
    );
    expect(dl['no_hardcoded_screens'], true);
  });

  test('مواصفة OpenAPI تحمل المسارات المفتاحية', () {
    final paths = (openapi['paths'] as Map).keys.cast<String>().toSet();
    expect(
      paths,
      containsAll([
        '/api/mobile/v1/auth/login',
        '/api/mobile/v1/auth/refresh',
        '/api/mobile/v1/bootstrap',
        '/api/mobile/v1/schema',
        '/api/mobile/v1/sync/{module}',
        '/api/mobile/v1/{module}',
        '/api/mobile/v1/{module}/{id}',
      ]),
    );
  });

  test('كل مسار يناديه التطبيق موجود في العقد بفعله — لا واجهة ميتة', () {
    String shape(String p) => p.replaceAll(RegExp(r'\{[^}]+\}'), '*');
    final known = {
      for (final e in (openapi['paths'] as Map).entries)
        for (final m in (e.value as Map).keys)
          '${'$m'.toUpperCase()} '
              '${shape('${e.key}').replaceFirst('/api/mobile/v1/', '')}',
    };
    // نداء حرفي: الفعل صريح أو قراءة، والمسار نص بمتغيراته.
    final call = RegExp(
      r"\b(?:read|getData|getPage|sendData|sendOnce|write|send|ApiRequest)\(\s*"
      r"(?:'(GET|POST|PUT|PATCH|DELETE)',\s*)?'([^'?]*/[^'?]*)'",
    );
    var seen = 0;
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final m in call.allMatches(f.readAsStringSync())) {
        final path = m[2]!.replaceAll(RegExp(r'\$\{[^}]+\}|\$\w+'), '*');
        // إجراء سجل باسمه الصريح يخدمه المسار العام للإجراءات.
        final key = '${m[1] ?? 'GET'} $path'.replaceFirst(
          RegExp(r'^POST \*/\*/actions/\w+$'),
          'POST */*/actions/*',
        );
        if (path.contains(r'${')) continue; // تعبير متداخل: له اختباره
        seen++;
        expect(known, contains(key), reason: f.path);
      }
    }
    expect(seen, greaterThan(90), reason: 'النمط يجب أن يلتقط النداءات فعلاً');
  });

  test('كل نداء في العقد مستعمل، أو متروك بسبب مكتوب', () {
    const unused = {
      // حضور آني وكتابة: أُزيلا بقرار — يلزمهما اتصال حي.
      'GET presence',
      'POST conversations/*/typing',
      'POST dm/threads/*/typing',
      // إدارة مالك: مركز المنصة في الويب.
      'GET push/admin/status',
      'POST push/admin/test',
      // يغني عنها غيرها: ask/stream، bootstrap، schema، work/today?date=، اللقطة.
      'POST ask',
      'GET context',
      'GET schema/modules',
      'GET work/daily-report',
      'GET openapi.json',
      // الرفع المقطع يغني عن المفرد، والتنزيل عن البث، والحذف واحداً واحداً.
      'POST files/attach',
      'DELETE ask/threads',
      'GET files/*/stream',
      // شاشات في الويب بعد v1.5.0: قائمتها في docs/mobile-feature-coverage.md،
      // وإشعارها يقول إنها في الويب.
      'GET ops/brief',
      'POST ops/brief',
      'GET ops/connect',
      'GET ops/connect/accounts/*',
      'GET ops/connect/catalogue',
      'GET ops/connect/sources/*',
      'GET ops/source-review/cases',
      'GET ops/source-review/cases/*',
      'GET ops/source-review/questions',
      'GET ops/source-review/record',
      'GET ops/store-sales',
      'GET ops/strategy/market',
      'POST ops/strategy/market/items/*/prices',
      'GET ops/strategy/market/pages',
      'POST ops/strategy/market/pages/*/read',
      'GET ops/strategy/market/rivals/*',
      'GET ops/strategy/markets',
      'GET ops/strategy/markets/*',
      'POST ops/strategy/markets/*/decision',
      'GET ops/strategy/presence',
      'GET ops/strategy/processes',
      'GET ops/strategy/processes/*',
      'GET ops/strategy/value',
      'GET ops/strategy/value/*',
      'POST ops/strategy/value/*/attest',
      // بنود v1.5.0 التي لم تُبن بعد: يخرج كل سطر مع بنده.
      'POST client-errors',
      'GET ops/compliance/risks',
      'POST ops/compliance/*/*/evidence/link',
      'POST ops/compliance/*/*/evidence/*/withdraw',
      'GET ops/outlook',
      'POST ops/outlook/followup',
      'POST ops/outlook/followup/reject',
      'GET ops/plans/*/difference',
      'GET ops/plans/*/versions/*',
      'GET ops/reports',
      'GET ops/reports/run/*',
      'GET ops/reports/saved',
      'POST ops/workforce/*/tasks',
      'POST ops/workforce/*/terms/*',
      'POST ops/workforce/tasks/*/take',
      'POST ops/workforce/runs/*/again',
      'POST ops/workforce/runs/*/followup',
      'POST ops/workforce/runs/*/followup/reject',
      'GET */*/reads',
    };
    final source = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart') && !f.path.contains('l10n'))
          f.readAsStringSync(),
    ].join('\n');
    final literals = {
      for (final m in RegExp(r"'([^'\n]*)'").allMatches(source))
        m[1]!.replaceAll(RegExp(r'\$\{[^}]+\}|\$\w+'), '*').split('?').first,
    };
    bool named(String path) =>
        literals.contains(path) ||
        // «*/approve» و«*/reject» من تعبير واحد في مستودع الاعتمادات.
        (path.startsWith('approvals/*/') &&
            source.contains(r"approvals/$id/${approve ?"));

    final idle = <String>{};
    for (final e in (openapi['paths'] as Map).entries) {
      final path = '${e.key}'
          .replaceFirst('/api/mobile/v1/', '')
          .replaceAll(RegExp(r'\{[^}]+\}'), '*');
      for (final m in (e.value as Map).keys) {
        final op = '${'$m'.toUpperCase()} $path';
        if (path == '*') continue; // قائمة الوحدة العامة: اسمها متغير
        if (unused.contains(op) || !named(path)) idle.add(op);
      }
    }
    expect(idle, unused);
  });
}
