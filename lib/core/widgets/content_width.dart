import 'package:material_ui/material_ui.dart';

/// Constrains screen content to a comfortable reading width on tablets and
/// landscape phones, while staying full-bleed on small portrait devices.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 720,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    // Align (not Center) with heightFactor 1: constrain the width, but let the
    // child keep its intrinsic height. This keeps full-height bodies working
    // while bottom bars and sheets stay compact.
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
  }
}
