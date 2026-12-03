import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animations/motion.dart';
import '../../../../core/theme/tokens/app_design_tokens.dart';
import '../note_editor_screen.dart';

/// Container-transform wrapper for a note preview.
///
/// Tapping the closed card expands it into the editor and collapsing on back
/// returns it to the card, using `OpenContainer` from `package:animations`.
/// Call [open] from the card's own tap handler so the ink ripple and haptics
/// still run.
///
/// The editor closes through `Navigator.maybePop`, which pops this container
/// route when it is open and the GoRouter page when the deep-link route is
/// used.
class NoteOpenContainer extends StatelessWidget {
  const NoteOpenContainer({
    super.key,
    required this.noteId,
    required this.builder,
    this.openColor,
    this.closedRadius,
  });

  final int noteId;

  /// Builds the closed state; call the supplied callback to open.
  final Widget Function(BuildContext context, VoidCallback open) builder;

  final Color? openColor;

  /// Matches the card radius so the transform has no visible seam.
  final double? closedRadius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    final surface = openColor ?? Theme.of(context).scaffoldBackgroundColor;

    return OpenContainer(
      transitionDuration: reduceMotion ? Duration.zero : AppMotion.base,
      transitionType: ContainerTransitionType.fade,
      tappable: false,
      closedColor: Colors.transparent,
      openColor: surface,
      middleColor: surface,
      closedElevation: 0,
      openElevation: 0,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(closedRadius ?? t.radius20),
      ),
      openShape: const RoundedRectangleBorder(),
      closedBuilder: (context, open) => builder(context, open),
      openBuilder: (context, close) => NoteEditorScreen(noteId: noteId),
    );
  }
}
