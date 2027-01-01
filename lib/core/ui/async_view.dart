/// حالات الشاشة الحتمية (§83) — تحميل/فارغ/خطأ/دون اتصال، لا شاشة بيضاء.
library;

import 'package:flutter/material.dart';

import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../errors/api_exception.dart';
import 'step_up_flow.dart';

/// ترجمة خطأ إلى نص عرض — التفريع على `code` حصراً (§31)، مع إظهار رسالة
/// الخادم العربية حيث تكون أدق، و`request_id` للتفاصيل التقنية.
String describeError(BuildContext context, Object error) {
  final l = AppLocalizations.of(context)!;
  if (error is NetworkException) {
    return error.maybeDone ? l.errMaybeSaved : l.errNetwork;
  }
  if (error is! ApiException) return l.stateError;
  // رد لا يقول مصير محاولة سبقته: لا يُترك ليظن أنها لم تُحفظ.
  if (error.maybeDone && error.httpStatus < 500) return l.errMaybeSaved;
  final serverMsg = error.message.isNotEmpty ? error.message : null;
  return switch (error.code) {
    ApiErrorCode.unauthenticated => l.errUnauthenticated,
    ApiErrorCode.forbidden || ApiErrorCode.insufficientScope => l.errForbidden,
    ApiErrorCode.resourceNotFound => l.errNotFound,
    ApiErrorCode.validationFailed => serverMsg ?? l.errValidation,
    ApiErrorCode.rateLimited => l.errRateLimited,
    ApiErrorCode.maintenance => l.maintenanceBody,
    ApiErrorCode.lockdown => l.lockdownBody,
    ApiErrorCode.accountRestricted => serverMsg ?? l.accountRestricted,
    ApiErrorCode.sessionRevoked => l.sessionRevoked,
    ApiErrorCode.serviceUnavailable => l.serverUnavailable,
    ApiErrorCode.incompleteReply => l.errIncomplete,
    // عاد عن تأكيد هويته. وما تستوفيه سياسة على الويب له جملة الخادم.
    ApiErrorCode.stepUpRequired when error.policy == null =>
      l.errStepUpDeclined,
    ApiErrorCode.businessRuleViolation ||
    ApiErrorCode.conflict ||
    ApiErrorCode.versionConflict ||
    ApiErrorCode.locked => serverMsg ?? l.stateError,
    ApiErrorCode.approvalRequired => serverMsg ?? l.approvalQueued,
    _ => serverMsg ?? l.errServer,
  };
}

/// رسم الحالة الصادق لكل خطأ: انقطاع ≠ منع ≠ عطل.
ArtKind _artOf(Object error) => switch (error) {
  NetworkException() => ArtKind.offline,
  ApiException(
    code: ApiErrorCode.forbidden || ApiErrorCode.insufficientScope,
  ) =>
    ArtKind.locked,
  _ => ArtKind.broken,
};

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final requestId = error is ApiException
        ? (error as ApiException).requestId
        : null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LynArt(_artOf(error)),
            const SizedBox(height: Gap.l),
            Text(
              describeError(context, error),
              textAlign: TextAlign.center,
              style: context.text.titleSmall,
            ),
            if (requestId != null) ...[
              const SizedBox(height: Gap.s),
              SelectableText(
                l.errRequestId(requestId),
                style: context.text.bodySmall,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: Gap.l),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(LynIcons.refreshCw, size: 18),
                label: Text(l.actionRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.message,
    this.hint,
    this.art = ArtKind.empty,
    this.action,
    this.onAction,
  });

  final String? message;
  final String? hint;
  final ArtKind art;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LynArt(art),
          const SizedBox(height: Gap.l),
          Text(
            message ?? AppLocalizations.of(context)!.stateEmpty,
            textAlign: TextAlign.center,
            style: context.text.titleSmall,
          ),
          if (hint != null) ...[
            const SizedBox(height: Gap.xs),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ],
          if (onAction != null) ...[
            const SizedBox(height: Gap.l),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}

/// غلاف قياسي لمحتوى غير متزامن.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.loading,
    this.error,
    required this.value,
    required this.builder,
    this.onRetry,
    this.emptyWhen,
    this.emptyMessage,
    this.emptyArt = ArtKind.empty,
  });

  final bool loading;
  final Object? error;
  final T? value;
  final Widget Function(BuildContext, T) builder;
  final VoidCallback? onRetry;
  final bool Function(T)? emptyWhen;
  final String? emptyMessage;
  final ArtKind emptyArt;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v != null) {
      if (emptyWhen?.call(v) ?? false) {
        return EmptyView(message: emptyMessage, art: emptyArt);
      }
      return builder(context, v);
    }
    if (loading) return const SkeletonList();
    if (error != null) return ErrorView(error: error!, onRetry: onRetry);
    return EmptyView(message: emptyMessage, art: emptyArt);
  }
}

/// محمّل شاشة كامل: هيكل أول مرة، سحب للتحديث، وعند فشل التحديث **يبقى ما
/// كان معروضاً** مع لافتة صادقة بوقته — الشبكة الضعيفة لا تفرّغ الشاشة.
class LoadView<T> extends StatefulWidget {
  const LoadView({
    super.key,
    required this.load,
    this.stands,
    required this.builder,
    this.onShown,
    this.emptyWhen,
    this.emptyMessage,
    this.emptyHint,
    this.emptyArt = ArtKind.empty,
  });

  final Future<T> Function() load;

  /// ما رفضه الخادم أو غاب لا يبقى معروضاً. إلا شاشة يُختار فيها ما يُقرأ (شركة،
  /// فترة): رفض المختار لا يمحو الذي قبله، متى قال الخادم الآن إنه ما زال له.
  final Future<bool> Function()? stands;

  /// يتبع المعروض: حين يصير الرد هو المعروض، لا حين يصل، و null حين يُسقَط.
  final void Function(T? now)? onShown;

  /// يبني قائمة قابلة للتمرير (غالباً [LynList]) — السحب للتحديث حولها.
  final Widget Function(
    BuildContext,
    T,
    Future<void> Function({bool acted}) reload,
  )
  builder;
  final bool Function(T)? emptyWhen;
  final String? emptyMessage;
  final String? emptyHint;
  final ArtKind emptyArt;

  @override
  State<LoadView<T>> createState() => LoadViewState<T>();
}

/// قال الخادم إن هذا ليس لهذا الحساب، أو لم يعد موجوداً.
bool isWithdrawn(Object e) =>
    e is ApiException &&
    (e.code == ApiErrorCode.forbidden ||
        e.code == ApiErrorCode.resourceNotFound);

class LoadViewState<T> extends State<LoadView<T>> {
  T? _value;
  bool _has = false;
  Object? _error;
  DateTime? _at;
  int _gen = 0; // يُسقط الرد البائت حين تتغير المرشحات أثناء الطلب

  @override
  void initState() {
    super.initState();
    reload();
  }

  /// المعروض سبقه فعل: قراءة تفشل بعده تُسقطه، فلا يُقرَّر على ما قد حُسم.
  bool _acted = false;

  /// آخر قراءة بدأت: من تجاوزته غيره ينتظرها، فلا يُقال «قُرئ» والمعروض قديم.
  Future<void> _last = Future.value();

  /// [acted] بعد فعل على المعروض. ومن غادر الشاشة لا يُقرأ له.
  Future<void> reload({bool acted = false}) {
    if (!mounted) return Future.value();
    _acted |= acted;
    return _last = _read();
  }

  Future<void> _read() async {
    final gen = ++_gen;
    if (_error != null) setState(() => _error = null);
    try {
      final v = await widget.load();
      if (!mounted) return;
      if (gen != _gen) return await _last;
      setState(() {
        widget.onShown?.call(v);
        _value = v;
        _has = true;
        _acted = false;
        _at = DateTime.now();
      });
    } on Object catch (e) {
      if (!mounted) return;
      if (gen != _gen) return await _last;
      var gone = _acted || isWithdrawn(e);
      if (gone && !_acted && _has && widget.stands != null) {
        gone = !await widget.stands!();
        if (!mounted) return;
        if (gen != _gen) return await _last;
      }
      setState(() {
        _error = e;
        if (gone || _acted) {
          _has = false;
          _value = null;
          widget.onShown?.call(null);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_has) {
      return _error == null
          ? const SkeletonList()
          : ErrorView(error: _error!, onRetry: reload);
    }
    final l = AppLocalizations.of(context)!;
    final v = _value as T;
    final Widget body;
    if (widget.emptyWhen?.call(v) ?? false) {
      body = LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: EmptyView(
              message: widget.emptyMessage,
              hint: widget.emptyHint,
              art: widget.emptyArt,
            ),
          ),
        ),
      );
    } else {
      body = widget.builder(context, v, reload);
    }
    return Column(
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 0),
            child: NoticeBar(
              '${describeError(context, _error!)} · '
              '${l.stateLastSynced(TimeOfDay.fromDateTime(_at!).format(context))}',
              icon: LynIcons.cloudOff,
              action: l.actionRetry,
              onAction: reload,
            ),
          ),
        Expanded(
          child: RefreshIndicator(onRefresh: reload, child: body),
        ),
      ],
    );
  }
}

/// ينفّذ فعلاً خادمياً ويقول نتيجته: لمسة نجاح، أو سبب الفشل مقروءاً.
/// يعيد `true` عند النجاح. التصعيد (`STEP_UP_REQUIRED`) يُعالج هنا مرة.
Future<bool> lynRun(
  BuildContext context,
  Future<void> Function() op, {
  String? done,
}) async {
  try {
    await runWithStepUp(context, op);
    if (context.mounted && done != null) lynToast(context, done);
    return true;
  } on Object catch (e) {
    if (e is! ApiException && e is! NetworkException) rethrow;
    if (context.mounted) {
      lynToast(context, describeError(context, e), error: true);
    }
    return false;
  }
}
