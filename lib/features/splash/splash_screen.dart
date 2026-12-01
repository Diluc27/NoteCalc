import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens/app_design_tokens.dart';

/// App opening animation — fades + scales in the NoteCalc wordmark,
/// then automatically navigates to the home route after [_totalDuration].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  /// Called when the splash animation finishes; the caller should navigate.
  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _animDuration = Duration(milliseconds: 900);
  static const _totalDuration = Duration(milliseconds: 1700);

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _dotFade;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _animDuration);

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _scale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _dotFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();

    Future.delayed(_totalDuration, () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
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
