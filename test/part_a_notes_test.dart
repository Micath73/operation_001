import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/controllers/bible_navigation_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/note_editor_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

LessonNote _bibleNote() {
  return LessonNote(
    id: 5,
    lessonId: 'bible:1:2:3',
    lessonTitle: 'Genesis',
    sourceType: NoteSource.bible,
    bibleBookId: '1',
    bibleBookName: 'Genesis',
    bibleChapter: 2,
    verseStart: 3,
    verseEnd: 4,
    bibleTranslation: 'NABRE',
    referenceLabel: 'Genesis 2:3-4 (NABRE)',
    body: 'A Bible reflection.',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    BibleNavigationController.instance.reset();
  });

  Future<void> pumpNotes(WidgetTester tester) async {
    final repository = LessonNoteRepository()..debugSeed([_bibleNote()]);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.lightTheme,
        home: Scaffold(body: NotesView(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Bible note editor shows Open verse and requests the passage', (
    tester,
  ) async {
    await pumpNotes(tester);

    await tester.tap(find.byKey(const ValueKey('lesson-note-edit-5')));
    await tester.pumpAndSettle();
    expect(find.text('Open verse'), findsOneWidget);

    await tester.tap(find.text('Open verse'));
    await tester.pumpAndSettle();

    final target = BibleNavigationController.instance.consume();
    expect(target, isNotNull);
    expect(target!.bookId, '1');
    expect(target.bookName, 'Genesis');
    expect(target.chapter, 2);
    expect(target.verseStart, 3);
    expect(target.verseEnd, 4);
    expect(target.translation, 'NABRE');
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the blue reference line opens the same passage', (
    tester,
  ) async {
    await pumpNotes(tester);

    final reference = find.byKey(const ValueKey('lesson-note-reference-5'));
    expect(reference, findsOneWidget);
    await tester.tap(reference);
    await tester.pumpAndSettle();

    final target = BibleNavigationController.instance.consume();
    expect(target, isNotNull);
    expect(target!.bookId, '1');
    expect(target.chapter, 2);
    expect(target.verseStart, 3);
    expect(target.verseEnd, 4);
    expect(target.translation, 'NABRE');
  });

  testWidgets('Open verse is hidden when the editor was opened from reader', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNoteEditorSheet(
                context,
                repository: LessonNoteRepository()..debugSeed([]),
                lessonId: 'bible:1:1:1',
                lessonTitle: 'Genesis',
                quotedText: '1  In the beginning...',
                sourceType: NoteSource.bible,
                referenceLabel: 'Genesis 1:1 (Douay-Rheims)',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Open verse'), findsNothing);
    expect(find.text('Add note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
