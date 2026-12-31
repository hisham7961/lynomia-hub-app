/// منتقي مرجع خادمي (§19): خيارات الحقل كما يحسبها الخادم للمستخدم الحالي.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';

typedef RefItem = ({String id, String name});

Future<RefItem?> pickRef(
  BuildContext context, {
  required String ref,
  required String title,
  Future<List<RefItem>> Function(String q)? load,
}) => showModalBottomSheet<RefItem>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _RefSheet(ref: ref, title: title, load: load),
);

class _RefSheet extends StatefulWidget {
  const _RefSheet({required this.ref, required this.title, this.load});

  final String ref, title;

  /// غير خيارات الحقول: سجلات وحدة يقرؤها المستخدم.
  final Future<List<RefItem>> Function(String q)? load;

  @override
  State<_RefSheet> createState() => _RefSheetState();
}

class _RefSheetState extends State<_RefSheet> {
  List<RefItem>? _items;
  Object? _error;
  Timer? _wait;
  int _gen = 0;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _typed(String q) {
    _q = q.trim();
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final gen = ++_gen;
    try {
      final items =
          await (widget.load?.call(_q) ??
              context.hub.modules.options(widget.ref, _q));
      if (mounted && gen == _gen) {
        setState(() {
          _items = items;
          _error = null;
        });
      }
    } on Object catch (e) {
      if (mounted && gen == _gen) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final people = widget.ref == 'users' || widget.ref == 'employees';
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .75,
      maxChildSize: .95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title, style: context.text.titleLarge),
                const SizedBox(height: Gap.m),
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: context.l.navSearch,
                    prefixIcon: const Icon(LynIcons.search),
                  ),
                  onChanged: _typed,
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<RefItem>>(
              loading: _items == null && _error == null,
              error: _error,
              value: _error == null ? _items : null,
              onRetry: _search,
              emptyWhen: (v) => v.isEmpty,
              builder: (context, items) => ListView.builder(
                controller: scroll,
                itemCount: items.length,
                itemBuilder: (context, i) => ListTile(
                  leading: people ? LynAvatar(items[i].name, size: 38) : null,
                  title: Text(items[i].name),
                  onTap: () => Navigator.pop(context, items[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
