/// البحث الشامل (§50) — سجلات ورسائل من حقل واحد: مهلة debounce وإسقاط الردود
/// البائتة، وكل نتيجة وجهة تُفتح بالملاحة العامة. لا بحث في خبيئة كسلطة.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/faces.g.dart';
import '../modules/module_schema.dart';
import 'message_path.dart';
import 'search_repository.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  int _generation = 0; // إسقاط الردود البائتة (إلغاء منطقي)
  bool _messages = false;
  List<SearchHit>? _hits;
  List<J>? _found;
  Object? _error;
  bool _loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _run(q.trim()));
  }

  Future<void> _run(String q) async {
    final gen = ++_generation;
    setState(() {
      _hits = null;
      _found = null;
      _error = null;
      _loading = q.length >= 2;
    });
    if (q.length < 2) return;
    try {
      final c = context.hub;
      if (_messages) {
        final r = (await c.channels.searchMessages(q)).l('results');
        if (mounted && gen == _generation) setState(() => _found = r);
      } else {
        final hits = await c.search.search(q);
        if (mounted && gen == _generation) setState(() => _hits = hits);
      }
    } on Object catch (e) {
      if (mounted && gen == _generation) setState(() => _error = e);
    } finally {
      if (mounted && gen == _generation) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: l.searchHint,
            prefixIcon: const Icon(LynIcons.search),
            suffixIcon: ListenableBuilder(
              listenable: _controller,
              builder: (_, _) => _controller.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: l.actionClose,
                      icon: const Icon(LynIcons.close),
                      onPressed: () {
                        _controller.clear();
                        _run('');
                      },
                    ),
            ),
          ),
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Segmented<bool>(
                items: [(false, l.searchRecords), (true, l.searchMessages)],
                value: _messages,
                onChanged: (v) {
                  _messages = v;
                  _run(_controller.text.trim());
                },
              ),
            ),
          ),
        ),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l = context.l;
    if (_loading) return const SkeletonList();
    if (_error != null) {
      return ErrorView(
        error: _error!,
        onRetry: () => _run(_controller.text.trim()),
      );
    }
    final hits = _hits;
    final found = _found;
    if (hits == null && found == null) return _start(context);
    final commands = _commands(context, _controller.text);
    if ((hits ?? found!).isEmpty && commands.isEmpty) {
      return EmptyView(
        message: l.searchNoResults,
        hint: l.searchTryOther,
        art: ArtKind.search,
      );
    }
    if (found != null) {
      return LynList(
        children: [
          Panel.rows([
            for (final m in found)
              LynRow(
                leading: LynAvatar(m.str('author')),
                title: m.str('excerpt'),
                titleLines: 2,
                subtitle:
                    '${m.str('author')} · ${context.ago(m.at('created_at'))}',
                onTap: switch (messagePath(m.o('target'))) {
                  final String path => () => context.push(path),
                  _ => null,
                },
              ),
          ]),
        ],
      );
    }
    // النتائج مجمّعة بوحدتها — العنوان مرة لا على كل سطر، والأوامر قبلها.
    final groups = <String, List<SearchHit>>{};
    for (final h in hits!) {
      (groups[h.label] ??= []).add(h);
    }
    return LynList(
      children: [
        if (commands.isNotEmpty) ...[
          SectionHead(l.searchGo),
          _chips(context, commands),
        ],
        for (final g in groups.entries) ...[
          SectionHead(g.key, count: g.value.length),
          for (final h in g.value)
            LynRow(
              icon: LynIcons.file,
              hue: kModuleHues[h.target.module] ?? Hue.graphite,
              title: h.name,
              onTap: () => context.push(h.target.routePath),
            ),
        ],
      ],
    );
  }

  /// قبل الكتابة: لوحة أوامر لا صفحة فارغة — إنشاء، وانتقال، من صلاحياته.
  Widget _start(BuildContext context) {
    final l = context.l;
    final all = _commands(context, null);
    return LynList(
      children: [
        Text(
          _controller.text.trim().length == 1
              ? l.searchMinChars
              : l.searchIntroHint,
          style: context.text.bodySmall,
        ),
        if (_create.isNotEmpty) ...[
          SectionHead(l.searchCreate),
          _chips(context, _create),
        ],
        SectionHead(l.searchGo),
        _chips(context, all),
      ],
    );
  }

  Widget _chips(BuildContext context, List<(IconData, String, String)> items) =>
      Wrap(
        spacing: Gap.s,
        runSpacing: Gap.s,
        children: [
          for (final (icon, label, path) in items)
            LinkChip(label, icon: icon, onTap: () => context.push(path)),
        ],
      );

  List<(IconData, String, String)> _create = const [];

  @override
  void initState() {
    super.initState();
    _loadCreate();
  }

  /// ما يملك المستخدم إنشاءه — من المخطط الخادمي وحده.
  Future<void> _loadCreate() async {
    try {
      final s = await context.hub.modules.schema();
      if (!mounted) return;
      setState(() {
        _create = [
          for (final k in const [
            'tasks',
            'issues',
            'meetings',
            'leaves',
            'fin',
          ])
            if (s.modules[k] case final ModuleSchema m when m.can.a)
              (LynIcons.plus, m.label, '/m/$k/new'),
        ];
      });
    } on ApiException {
      // الأوامر إضافة — البحث يعمل بلاها.
    } on NetworkException {
      // كذلك.
    }
  }

  List<(IconData, String, String)> _commands(BuildContext context, String? q) {
    final l = context.l;
    final needle = q?.trim() ?? '';
    return [
      for (final c in [
        (LynIcons.stamp, l.approvalsTitle, '/approvals'),
        (LynIcons.clock, l.workdayTitle, '/workday'),
        (LynIcons.notebookPen, l.reportsTitle, '/reports'),
        (LynIcons.calendarDays, l.agendaTitle, '/agenda'),
        (LynIcons.messageCircle, l.messagesTitle, '/messages'),
        (LynIcons.scanLine, l.scannerTitle, '/scanner'),
        (LynIcons.package, l.custodyTitle, '/custody'),
        (LynIcons.bookmark, l.savedTitle, '/saved'),
      ])
        if (q == null || c.$2.contains(needle)) c,
    ];
  }
}
