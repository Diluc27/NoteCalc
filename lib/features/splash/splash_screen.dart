import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/animations/motion.dart';
import '../../core/theme/tokens/app_design_tokens.dart';

/// App opening animation — fades + scales in the NoteCalc wordmark, then
/// automatically navigates to the home route after the hand-off delay.
///
/// The logo itself animates for [AppMotion.slow]; the splash then holds for a
/// short beat before the list fades through. Under reduce-motion the logo is
/// shown instantly (no scale) and the hand-off happens sooner.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  /// Called when the splash animation finishes; the caller should navigate.
  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  Animation<double>? _scaleOverride;
  late final Animation<double> _dotFade;
  Timer? _handoffTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: AppMotion.slow);

    _fade = CurvedAnimation(parent: _controller, curve: AppMotion.easeOutCubic);

    _dotFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final reduceMotion = AppMotion.prefersReducedMotion(context);
    if (reduceMotion) {
      // Instant: no scale, no fade ramp — the wordmark is simply there.
      _scaleOverride = const AlwaysStoppedAnimation(1);
      _controller.duration = Duration.zero;
    }

    _controller.forward();

    final hold = reduceMotion
        ? AppMotion.fast
        : const Duration(milliseconds: 900);
    _handoffTimer = Timer(hold, () {
      if (mounted) widget.onDone();
    });
  }

  Animation<double> _scale() =>
      _scaleOverride ??
      Tween<double>(begin: 0.86, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: AppMotion.easeOutCubic),
      );

  @override
  void dispose() {
    _handoffTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      // Matches the native launch background in android/res/values(-night)
      // and the iOS LaunchScreen colour asset, so there is no flash at
      // hand-off.
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Icon mark ────────────────────────────────────────────
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(t.radius20),
                    boxShadow: [
                      BoxShadow(
                        color: t.accent.withValues(alpha: 0.30),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'N',
                      style: AppTypeScale.display(
                        context: context,
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Wordmark ─────────────────────────────────────────────
                Text(
                  'NoteCalc',
                  style: AppTypeScale.display(
                    context: context,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 6),

                // ── Tagline ──────────────────────────────────────────────
                FadeTransition(
                  opacity: _dotFade,
                  child: Text(
                    'Notes that do the math',
                    style: AppTypeScale.body(
                      context: context,
                      fontSize: 14,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
