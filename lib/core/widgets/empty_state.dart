import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';

/// Kinds of empty state used across the app. Each is drawn in code with a
/// [CustomPainter] so there are no image assets to manage.
enum EmptyIllustrationKind { notes, search, folders, trash }

/// Line-art illustration in the single accent color.
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({
    super.key,
    required this.kind,
    this.size = 96,
  });

  /// Global kill switch for the ambient float.
  ///
  /// Widget/golden tests disable it (`test/flutter_test_config.dart`) so
  /// `pumpAndSettle` can finish — a repeating animation never settles.
  static bool idleMotionEnabled = true;

  final EmptyIllustrationKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    final art = CustomPaint(
      size: Size.square(size),
      painter: _EmptyPainter(
        kind: kind,
        accent: t.accent,
        soft: t.accent.withValues(alpha: 0.18),
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: idleMotionEnabled && !reduceMotion
          ? _IdleFloat(child: art)
          : art,
    );
  }
}

/// Very slow, very small vertical drift that keeps the empty screen alive
/// without pulling the eye away from the message.
class _IdleFloat extends StatefulWidget {
  const _IdleFloat({required this.child});

  final Widget child;

  @override
  State<_IdleFloat> createState() => _IdleFloatState();
}

class _IdleFloatState extends State<_IdleFloat>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(milliseconds: 2600);
  static const _amplitude = 5.0;

  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _period)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    if (reduceMotion) return widget.child;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        // Ease in and out of the drift with a sine wave so there is no
        // visible turnaround at either end.
        final phase = Curves.easeInOut.transform(
          (1 - (2 * _ctrl.value - 1).abs()).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, -_amplitude * phase),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _EmptyPainter extends CustomPainter {
  _EmptyPainter({
    required this.kind,
    required this.accent,
    required this.soft,
  });

  final EmptyIllustrationKind kind;
  final Color accent;
  final Color soft;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 96;
    final stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final faint = Paint()
      ..color = accent.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = soft
      ..style = PaintingStyle.fill;

    switch (kind) {
      case EmptyIllustrationKind.notes:
        final page = RRect.fromRectAndRadius(
          Rect.fromLTWH(22 * s, 16 * s, 44 * s, 60 * s),
          Radius.circular(6 * s),
        );
        canvas.drawRRect(page, fill);
        canvas.drawRRect(page, stroke);
        for (final y in [32.0, 43.0, 54.0]) {
          canvas.drawLine(
            Offset(32 * s, y * s),
            Offset(y == 54 ? 46 * s : 56 * s, y * s),
            faint,
          );
        }
        canvas.drawLine(
          Offset(58 * s, 60 * s),
          Offset(70 * s, 66 * s),
          stroke,
        );
        canvas.drawLine(
          Offset(70 * s, 66 * s),
          Offset(58 * s, 72 * s),
          stroke,
        );
        canvas.drawCircle(Offset(72 * s, 22 * s), 6 * s, stroke);
      case EmptyIllustrationKind.search:
        canvas.drawCircle(Offset(40 * s, 40 * s), 21 * s, fill);
        canvas.drawCircle(Offset(40 * s, 40 * s), 21 * s, stroke);
        canvas.drawLine(
          Offset(56 * s, 56 * s),
          Offset(72 * s, 72 * s),
          stroke,
        );
        canvas.drawLine(
          Offset(32 * s, 40 * s),
          Offset(48 * s, 40 * s),
          faint,
        );
      case EmptyIllustrationKind.folders:
        final folder = Path()
          ..moveTo(18 * s, 30 * s)
          ..lineTo(40 * s, 30 * s)
          ..lineTo(46 * s, 38 * s)
          ..lineTo(78 * s, 38 * s)
          ..lineTo(78 * s, 72 * s)
          ..lineTo(18 * s, 72 * s)
          ..close();
        canvas.drawPath(folder, fill);
        canvas.drawPath(folder, stroke);
        canvas.drawLine(
          Offset(28 * s, 52 * s),
          Offset(58 * s, 52 * s),
          faint,
        );
        canvas.drawLine(
          Offset(28 * s, 60 * s),
          Offset(50 * s, 60 * s),
          faint,
        );
      case EmptyIllustrationKind.trash:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(28 * s, 30 * s, 40 * s, 46 * s),
            Radius.circular(6 * s),
          ),
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(28 * s, 30 * s, 40 * s, 46 * s),
            Radius.circular(6 * s),
          ),
          stroke,
        );
        canvas.drawLine(
          Offset(20 * s, 28 * s),
          Offset(76 * s, 28 * s),
          stroke,
        );
        canvas.drawLine(
          Offset(40 * s, 20 * s),
          Offset(56 * s, 20 * s),
          stroke,
        );
        canvas.drawLine(
          Offset(42 * s, 42 * s),
          Offset(42 * s, 64 * s),
          faint,
        );
        canvas.drawLine(
          Offset(54 * s, 42 * s),
          Offset(54 * s, 64 * s),
          faint,
        );
        canvas.drawCircle(Offset(70 * s, 18 * s), 5 * s, faint);
    }
  }

  @override
  bool shouldRepaint(_EmptyPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.accent != accent ||
      oldDelegate.soft != soft;
}

/// Shown when a list has no items: a drawn illustration, a plain-language
/// title, one helpful line and (usually) the single action that fills it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.kind = EmptyIllustrationKind.notes,
    this.action,
  });

  final String title;
  final String body;
  final EmptyIllustrationKind kind;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyIllustration(kind: kind),
            const SizedBox(height: 18),
            Text(
              title,
              style: AppTypeScale.title(context: context, fontSize: 17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                body,
                style: AppTypeScale.body(
                  context: context,
                  fontSize: 13.5,
                  color: t.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 22),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
