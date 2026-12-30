/// الماسح (§70) — كاميرا ← رمز ← حل خادمي ← ملاحة للكيان المخول.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/di/app_scope.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';

/// مصدر الرموز: الكاميرا، أو بديل يُحقن في الاختبار.
typedef ScanView = Widget Function(
  MobileScannerController controller,
  void Function(String code) onCode,
);

Widget _camera(
  MobileScannerController controller,
  void Function(String code) onCode,
) => MobileScanner(
  controller: controller,
  onDetect: (capture) {
    final code = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .where((v) => v.isNotEmpty)
        .firstOrNull;
    if (code != null) onCode(code);
  },
);

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, this.pick = false, this.view = _camera});

  final ScanView view;

  /// يعيد الرمز الخام للمستدعي (مسح الجرد) بدل حله وفتح سجله.
  final bool pick;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _controller = MobileScannerController();
  bool _resolving = false;
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onCode(String code) async {
    if (_resolving) return;
    if (widget.pick) {
      _resolving = true;
      Navigator.of(context).pop(code);
      return;
    }

    final l = AppLocalizations.of(context)!;
    setState(() {
      _resolving = true;
      _message = null;
    });
    try {
      // المحلل الخادمي هو الحقيقة — لا تفسير محلي للرمز (§70).
      final target = await AppScope.of(context).identity.resolve(code);
      if (!mounted) return;
      if (target == null) {
        setState(() => _message = l.scannerNotFound);
      } else {
        context.pushReplacement(target.routePath);
        return;
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _message = e.code == ApiErrorCode.resourceNotFound
            ? l.scannerNotFound
            : describeError(context, e),
      );
    } on NetworkException {
      if (!mounted) return;
      setState(() => _message = l.errNetwork);
    } finally {
      if (mounted) {
        // مهلة قصيرة قبل السماح بمسح جديد — منع وابل من نداءات الحل.
        await Future<void>.delayed(const Duration(seconds: 1));
        if (mounted) setState(() => _resolving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final failed = _message != null && !_resolving;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(
          l.scannerTitle,
          style: context.text.titleLarge!.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: l.scannerTorch,
            icon: const Icon(LynIcons.zap),
            onPressed: _controller.toggleTorch,
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          widget.view(_controller, _onCode),
          // نافذة المسح: إطار بزوايا الإشارة، والباقي معتم.
          IgnorePointer(
            child: CustomPaint(
              painter: _FramePainter(
                failed ? context.lyn.hue(Hue.coral).lit : context.lyn.hot,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(Gap.l),
                padding: const EdgeInsets.symmetric(
                  horizontal: Gap.xl,
                  vertical: Gap.m,
                ),
                decoration: ShapeDecoration(
                  color: Colors.black.withValues(alpha: .82),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  _resolving ? l.stateLoading : (_message ?? l.scannerHint),
                  style: context.text.bodyMedium!.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = (size.shortestSide * .68).clamp(200.0, 380.0);
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset(0, -size.height * .05)),
        width: side,
        height: side,
      ),
      const Radius.circular(Corner.tile),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(box),
      ),
      Paint()..color = Colors.black.withValues(alpha: .55),
    );
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    // الزاوية العليا اليسرى تُرسم مرة وتُعكس في الأربع.
    final r = box.trRadiusX, arm = side * .12;
    final corner = Path()
      ..moveTo(0, r + arm)
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..lineTo(r + arm, 0);
    for (final (x, y, sx, sy) in [
      (box.left, box.top, 1.0, 1.0),
      (box.right, box.top, -1.0, 1.0),
      (box.left, box.bottom, 1.0, -1.0),
      (box.right, box.bottom, -1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(x, y)
        ..scale(sx, sy)
        ..drawPath(corner, pen)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
