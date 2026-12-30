/// قائمة الوحدة العامة (§19) — أي وحدة يبثها المخطط، بوجه طبيعتها أو سطوراً
/// بتفضيل محلي: بحث، ترشيح بالمرحلة، فرز، ترقيم لانهائي،
/// إنشاء حيث `can.a`، وسقوط للخبيئة المشفرة عند الانقطاع للوحدات القابلة (§60).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/api_exception.dart';
import '../../core/sync/sync_engine.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'faces.dart';
import 'faces.g.dart';
import 'module_repository.dart';
import 'module_schema.dart';
import 'record_view.dart';

class ModuleListScreen extends StatefulWidget {
  const ModuleListScreen({super.key, required this.module});

  final String module;

  @override
  State<ModuleListScreen> createState() => _ModuleListScreenState();
}

class _ModuleListScreenState extends State<ModuleListScreen> {
  final _scroll = ScrollController();
  final _searchController = TextEditingController();

  ModuleSchema? _schema;
  final List<RecordData> _records = [];
  CachedModule? _cachedFallback;
  Object? _error;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  String _query = '';
  String? _sort, _status;
  bool _desc = false, _rows = false;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
    _start();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final rows = await context.hub.prefs.get('list.${widget.module}');
    if (!mounted) return;
    _rows = rows == 'rows';
    await _load();
  }

  /// `quiet`: تحديث بعد العودة من سجل — القائمة تبقى معروضة أثناءه.
  Future<void> _load({bool reset = true, bool quiet = false}) async {
    final c = context.hub;
    final gen = ++_gen;
    // الرقم يتقدم بعد وصول صفحته — فشل لا يقفز فوقها.
    final wanted = reset ? 1 : _page + 1;
    if (reset && !quiet) {
      setState(() {
        _loading = true;
        _error = null;
        _cachedFallback = null;
      });
    }
    try {
      final snapshot = await c.modules.schema();
      final schema = snapshot.modules[widget.module];
      // الترتيب الطبيعي للوجه يُطلب من الخادم — لا فرز محلي لصفحة ناقصة.
      final face = _face == null ? null : layoutOf(_face!);
      final natural = face?.sort == null
          ? null
          : kFaces[widget.module]!.$2[face!.sort];
      final useNatural =
          _sort == null && natural != null && schema?.field(natural) != null;
      final page = await c.modules.list(
        widget.module,
        page: wanted,
        q: _query,
        status: _status,
        sort: _sort ?? (useNatural ? natural : null),
        dir: _sort == null && !useNatural
            ? null
            : (_sort == null ? face!.desc : _desc)
            ? 'desc'
            : 'asc',
      );
      if (!mounted || gen != _gen) return;
      setState(() {
        _schema = schema;
        if (reset) _records.clear();
        _records.addAll(page.items);
        _page = wanted;
        _hasMore = page.hasMore;
        _loading = false;
        _loadingMore = false;
      });
      // القائمة الحية نجحت ⇒ تُملأ الخبيئة في الخلفية للأصناف القابلة وحدها،
      // ويُمحى أثر غيرها (§60 §62).
      if (reset && !quiet && _query.isEmpty && _status == null) {
        unawaited(c.syncScheduler.syncOnOpen(widget.module, schema));
      }
    } on Object catch (e) {
      if (!mounted || gen != _gen) return;
      // انقطاع ⇒ سقوط صادق للخبيئة إن كانت الوحدة قابلة للتخبئة (§60 §83).
      CachedModule? cached;
      final schema = _schema ?? c.modules.lastSchema?.modules[widget.module];
      if (e is NetworkException &&
          _query.isEmpty &&
          _status == null &&
          (schema == null || isCacheableClass(schema.syncClass))) {
        cached = await c.sync.readCached(widget.module);
      }
      if (!mounted) return;
      setState(() {
        _schema ??= schema;
        _error = e;
        _cachedFallback = cached;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _maybeLoadMore() {
    if (!_hasMore || _loadingMore || _loading) return;
    if (_scroll.position.extentAfter > 400) return;
    setState(() => _loadingMore = true);
    _load(reset: false);
  }

  void _onSearch(String q) {
    _query = q.trim();
    _load();
  }

  Future<void> _setRows(bool v) async {
    setState(() => _rows = v);
    await context.hub.prefs.set('list.${widget.module}', v ? 'rows' : null);
  }

  Face? get _face => _rows ? null : kFaces[widget.module]?.$1;

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await _load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final schema = _schema;
    final title = schema?.label ?? widget.module;
    final stages = schema == null
        ? const <String>[]
        : stageField(schema)?.options ?? const <String>[];
    final hasFace = kFaces.containsKey(widget.module);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (hasFace)
            IconButton(
              tooltip: _rows ? l.listAsFace : l.listAsRows,
              icon: Icon(_rows ? LynIcons.layoutGrid : LynIcons.listChecks),
              onPressed: () => _setRows(!_rows),
            ),
          if (schema != null && schema.fields.isNotEmpty)
            PopupMenuButton<String?>(
              icon: const Icon(LynIcons.arrowUpDown),
              tooltip: l.moduleSort,
              onSelected: (key) {
                _desc = key == _sort ? !_desc : false;
                _sort = key == '' ? null : key;
                _load();
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: '', child: Text(l.listNewest)),
                for (final f
                    in schema.fields
                        .where(
                          (f) => const {
                            'text',
                            'num',
                            'date',
                            'dt',
                            'sel',
                          }.contains(f.type),
                        )
                        .take(8))
                  PopupMenuItem(
                    value: f.key,
                    child: Row(
                      children: [
                        Expanded(child: Text(f.label)),
                        if (_sort == f.key)
                          Icon(
                            _desc ? LynIcons.trendingDown : LynIcons.trendingUp,
                            size: 16,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
      floatingActionButton: (schema?.can.a ?? false)
          ? FloatingActionButton(
              tooltip: l.actionCreate,
              onPressed: () => _open('/m/${widget.module}/new'),
              child: const Icon(LynIcons.plus),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l.moduleSearchHint(title),
                prefixIcon: const Icon(LynIcons.search),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: _onSearch,
            ),
          ),
          if (stages.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.s),
              child: FilterChips<String?>(
                padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                items: [
                  (null, l.listFilterAll),
                  for (final s in stages) (s, s),
                ],
                value: _status,
                onChanged: (s) {
                  _status = s;
                  _load();
                },
              ),
            ),
          Expanded(child: _body(l)),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l) {
    if (_loading) return const SkeletonList();

    // وضع الخبيئة دون اتصال — لافتة بائت صادقة (§83 §84).
    final cached = _cachedFallback;
    if (_error != null && cached != null && cached.records.isNotEmpty) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            child: NoticeBar(
              [
                l.stateOfflineCached,
                if (cached.syncedAt case final at?)
                  l.stateOfflineSyncedAt(context.ago(at)),
              ].join(' · '),
              icon: LynIcons.cloudOff,
              action: l.actionRetry,
              onAction: _load,
            ),
          ),
          Expanded(
            child: _list([for (final r in cached.records) RecordData(r)]),
          ),
        ],
      );
    }

    if (_error != null && _records.isEmpty) {
      return ErrorView(error: _error!, onRetry: _load);
    }
    if (_records.isEmpty) {
      final filtered = _query.isNotEmpty || _status != null;
      return EmptyView(
        message: filtered ? l.listEmptyFilter : l.listEmpty,
        art: filtered ? ArtKind.search : ArtKind.empty,
        action: filtered ? l.listFilterAll : null,
        onAction: filtered
            ? () {
                _searchController.clear();
                _query = '';
                _status = null;
                _load();
              }
            : null,
      );
    }
    return RefreshIndicator(onRefresh: _load, child: _list(_records));
  }

  /// القائمة بوجه الوحدة: شبكة بطاقات، أو بلاطات سطور مجموعة بتاريخها.
  Widget _list(List<RecordData> records) {
    final face = _face;
    final layout = face == null ? const FaceLayout() : layoutOf(face);
    final views = [
      for (final r in records) RecordView(widget.module, _schema, r),
    ];
    Widget item(RecordView v) {
      void open() => _open('/r/${widget.module}/${v.rec.id}');
      return face == null
          ? RecordRow(v, onTap: open)
          : FaceItem(v, onTap: open);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final wide = math.min(box.maxWidth, 1200.0);
        final cols = layout.min == 0
            ? 1
            : math.max(1, ((wide - Gap.l) / (layout.min + Gap.m)).floor());
        // كتل: صف بطاقات، أو مجموعة سطور تحت عنوانها.
        final blocks = <Widget>[];
        if (layout.min > 0) {
          for (var i = 0; i < views.length; i += cols) {
            blocks.add(
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.m),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var k = 0; k < cols; k++) ...[
                      if (k > 0) const SizedBox(width: Gap.m),
                      Expanded(
                        child: i + k < views.length
                            ? item(views[i + k])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }
        } else {
          var i = 0;
          while (i < views.length) {
            final label = face == null
                ? null
                : groupLabel(context, face, views[i]);
            final run = <RecordView>[views[i++]];
            while (i < views.length &&
                run.length < 25 &&
                (face == null ? null : groupLabel(context, face, views[i])) ==
                    label) {
              run.add(views[i++]);
            }
            blocks.add(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (label != null) SectionHead(label),
                  Panel.rows([for (final v in run) item(v)]),
                  const SizedBox(height: Gap.m),
                ],
              ),
            );
          }
        }
        final side = math.max(Gap.l, (box.maxWidth - wide) / 2);
        return ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, Gap.xs, side, 96),
          itemCount: blocks.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, i) => i < blocks.length
              ? blocks[i]
              : const Padding(
                  padding: EdgeInsets.all(Gap.l),
                  child: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}
