import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notecalc/app.dart';
import 'package:notecalc/features/folders/providers/folders_providers.dart';
import 'package:notecalc/features/notes/providers/notes_providers.dart';

void main() {
  testWidgets('NoteCalcApp renders NotesListScreen after splash',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeNotesProvider.overrideWith((ref) => Stream.value(const [])),
          foldersListProvider.overrideWith((ref) => Stream.value(const [])),
          allTagsProvider.overrideWith((ref) => Stream.value(const [])),
          noteTagMapProvider.overrideWith((ref) => Stream.value(const {})),
        ],
        child: const NoteCalcApp(),
      ),
    );

    // Advance past SplashScreen's 1700ms delay and settle route transition.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
