import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  LessonNote note(
    int index, {
    String lessonId = 'assets/json/lessons/lesson_one.json',
    String title = 'Lesson One',
    String titleAm = 'ትምህርት አንድ',
  }) {
    final timestamp = DateTime(2026, 1, 1).add(Duration(minutes: index));
    return LessonNote(
      id: index + 1,
      lessonId: lessonId,
      lessonTitle: title,
      lessonTitleAm: titleAm,
      blockIndex: index.isEven ? null : index,
      quotedText: index.isEven ? null : 'Quoted text for note $index',
      body: 'Note body $index',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  Future<void> pumpNotes(
    WidgetTester tester, {
    required bool amharic,
    required List<LessonNote> notes,
  }) async {
    await LanguageController.instance.setLanguage(amharic ? 'am' : 'en');
    final repository = LessonNoteRepository()..debugSeed(notes);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(amharic ? 'am' : 'en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(body: NotesView(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final amharic in [false, true]) {
    final language = amharic ? 'Amharic' : 'English';

    testWidgets('shows the friendly empty state ($language)', (tester) async {
      final l10n = await AppLocalizations.delegate.load(
        Locale(amharic ? 'am' : 'en'),
      );
      await pumpNotes(tester, amharic: amharic, notes: const []);

      expect(find.text(l10n.notesEmptyTitle), findsOneWidget);
      expect(find.text(l10n.notesEmptyBody), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows one note with its lesson header ($language)', (
      tester,
    ) async {
      final l10n = await AppLocalizations.delegate.load(
        Locale(amharic ? 'am' : 'en'),
      );
      await pumpNotes(tester, amharic: amharic, notes: [note(0)]);

      // The lesson title appears once as the group header; the card leads
      // with the note body because the note has no title.
      expect(
        find.text(amharic ? 'ትምህርት አንድ' : 'Lesson One'),
        findsOneWidget,
      );
      expect(find.text('Note body 0'), findsOneWidget);
      expect(find.text(l10n.notesSearchHint), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders thirty notes without layout errors ($language)', (
      tester,
    ) async {
      final notes = List<LessonNote>.generate(30, (index) {
        final group = index % 3;
        return note(
          index,
          lessonId: 'assets/json/lessons/lesson_$group.json',
          title: 'Lesson $group',
          titleAm: 'ትምህርት $group',
        );
      });
      await pumpNotes(tester, amharic: amharic, notes: notes);

      expect(find.byType(NotesView), findsOneWidget);
      // The most recently updated note is rendered first.
      expect(find.text('Note body 29'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
