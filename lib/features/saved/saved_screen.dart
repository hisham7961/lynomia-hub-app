/// المحفوظات — قصاصات مقتبسة من محادثاتها، كل واحدة تعود إلى مكانها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../search/message_path.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.savedTitle)),
      body: LoadView<J>(
        load: context.hub.channels.saved,
        emptyWhen: (d) => d.l('saved').isEmpty,
        emptyMessage: l.savedEmpty,
        emptyHint: l.savedEmptyHint,
        builder: (context, d, reload) => LynList(
          children: [
            AutoGrid(
              children: [
                for (final s in d.l('saved'))
                  Paper(
                    hue: Hue.violet,
                    onTap:
                        s.b('available') && messagePath(s.o('target')) != null
                        ? () => context.push(messagePath(s.o('target'))!)
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          s.b('available') ? s.str('title') : l.savedGone,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyLarge!.copyWith(
                            color: s.b('available') ? null : context.lyn.ink3,
                          ),
                        ),
                        if (s.s('note') != null) ...[
                          const SizedBox(height: Gap.s),
                          Text(s.str('note'), style: context.text.bodySmall),
                        ],
                        const SizedBox(height: Gap.m),
                        Row(
                          children: [
                            if (s.s('author') != null) ...[
                              LynAvatar(s.str('author'), size: 26),
                              const SizedBox(width: Gap.s),
                            ],
                            Expanded(
                              child: Text(
                                [
                                  s.str('author'),
                                  context.ago(s.at('saved_at')),
                                ].where((x) => x.isNotEmpty).join(' · '),
                                style: context.text.labelSmall,
                              ),
                            ),
                            IconButton(
                              tooltip: l.savedRemove,
                              icon: const Icon(LynIcons.circleX, size: 18),
                              onPressed: () async {
                                if (await lynRun(
                                  context,
                                  () =>
                                      context.hub.channels.unsave(s.str('id')),
                                )) {
                                  await reload();
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
