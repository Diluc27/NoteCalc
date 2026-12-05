import 'package:material_ui/material_ui.dart';

import '../parsing/emoji_dictionary.dart';
import '../theme/tokens/app_design_tokens.dart';
import 'app_bottom_sheet.dart';
import 'pressable_scale.dart';

/// A small emoji grid in a bottom sheet. [extra] lets callers put custom
/// entries first. Returns the picked emoji, or null when dismissed.
Future<String?> showEmojiPicker(
  BuildContext context, {
  String? selected,
  Iterable<String> extra = const [],
}) {
  final seen = <String>{};
  final choices = [
    for (final emoji in [...extra, ...emojiChoices])
      if (seen.add(emoji)) emoji,
  ];

  return AppBottomSheet.show<String>(
    context,
    title: 'Choose an emoji',
    builder: (sheetContext) {
      final t = sheetContext.tokens;
      return SizedBox(
        height: 320,
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: choices.length,
          itemBuilder: (context, index) {
            final emoji = choices[index];
            final isSelected = emoji == selected;
            return PressableScale(
              onTap: () => Navigator.of(sheetContext).pop(emoji),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? t.accent.withValues(alpha: 0.14)
                      : t.surfaceSunken,
                  borderRadius: BorderRadius.circular(t.radius10),
                  border: Border.all(
                    color: isSelected ? t.accent : Colors.transparent,
                  ),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            );
          },
        ),
      );
    },
  );
}
