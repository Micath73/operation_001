import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:operation_001/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  LessonNote note(
    int id, {
    String? title,
    String body = '',
    String lessonId = 'assets/json/lessons/lesson_one.json',
    String lessonTitle = 'Lesson One',
    String? lessonTitleAm,
    DateTime? updated,
  }) {
    final time = updated ?? DateTime(2026, 1, 1).add(Duration(minutes: id));
    return LessonNote(
      id: id,
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      lessonTitleAm: lessonTitleAm,
      blockIndex: id,
      quotedText: 'Quote $id',
      body: body.isEmpty ? 'Body $id' : body,
      title: title,
      createdAt: time,
      updatedAt: time,
    );
  }

  LessonNote bibleNote(
    int id, {
    String book = 'Genesis',
    String bookId = '1',
    int chapter = 1,
    int start = 1,
    int? end,
    String? reference,
    DateTime? updated,
  }) {
    final time = updated ?? DateTime(2026, 1, 1).add(Duration(minutes: id));
    return LessonNote(
      id: id,
      lessonId: 'bible:$bookId:$chapter:$start',
      lessonTitle: book,
      sourceType: NoteSource.bible,
      bibleBookId: bookId,
      bibleBookName: book,
      bibleChapter: chapter,
      verseStart: start,
      verseEnd: end ?? start,
      bibleTranslation: 'NABRE',
      referenceLabel: reference ?? '$book $chapter:$start',
      body: 'Bible body $id',
      createdAt: time,
      updatedAt: time,
    );
  }

  Future<void> pumpNotes(
    WidgetTester tester, {
    required List<LessonNote> notes,
    bool amharic = false,
    ThemeData? theme,
    double textScale = 1,
  }) async {
    await LanguageController.instance.setLanguage(amharic ? 'am' : 'en');
    final repository = LessonNoteRepository()..debugSeed(notes);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(amharic ? 'am' : 'en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: theme ?? AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: NotesView(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();
  }

  double topOf(WidgetTester tester, int noteId) {
    return tester.getTopLeft(find.byKey(ValueKey('lesson-note-$noteId'))).dy;
  }

  group('LessonNote headline fallback', () {
    test('uses the first body line when untitled', () {
      final untitled = LessonNote(
        lessonId: 'lesson',
        lessonTitle: 'Lesson',
        body: 'First line\nSecond line\nThird line',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      expect(untitled.headline, 'First line');
      expect(untitled.bodyBelowHeadline, 'Second line\nThird line');
    });

    test('uses the title and keeps the whole body when titled', () {
      final titled = LessonNote(
        lessonId: 'lesson',
        lessonTitle: 'Lesson',
        title: '  My title  ',
        body: 'First line\nSecond line',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      expect(titled.headline, 'My title');
      expect(titled.bodyBelowHeadline, 'First line\nSecond line');
    });

    test('single-line untitled body has no remainder', () {
      final note = LessonNote(
        lessonId: 'lesson',
        lessonTitle: 'Lesson',
        body: 'Only line',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      expect(note.headline, 'Only line');
      expect(note.bodyBelowHeadline, isEmpty);
    });
  });

  testWidgets('untitled notes lead with the first line, titled notes boldly', (
    tester,
  ) async {
    await pumpNotes(
      tester,
      notes: [
        note(1, body: 'Headline here\nRest of the body'),
        note(2, title: 'Explicit title', body: 'Body under title'),
      ],
    );

    expect(find.text('Headline here'), findsOneWidget);
    expect(find.text('Rest of the body'), findsOneWidget);
    expect(find.text('Explicit title'), findsOneWidget);
    expect(find.text('Body under title'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter chips show counts and narrow the list', (tester) async {
    await pumpNotes(
      tester,
      notes: [
        note(1, lessonId: 'lesson-a'),
        note(2, lessonId: 'lesson-b'),
        bibleNote(3),
      ],
    );

    expect(find.text('All 3'), findsOneWidget);
    expect(find.text('Lessons 2'), findsOneWidget);
    expect(find.text('Bible 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notes-filter-bible')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-note-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('notes-filter-lessons')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-note-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-3')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All shows labeled sections and groups notes by source', (
    tester,
  ) async {
    await pumpNotes(
      tester,
      notes: [
        note(1, lessonId: 'lesson-a'),
        note(2, lessonId: 'lesson-a'),
        bibleNote(3, book: 'Genesis'),
        bibleNote(4, book: 'Genesis', start: 2),
      ],
    );

    expect(find.text('LESSONS'), findsOneWidget);
    expect(find.text('BIBLE'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notes-group-l:lesson-a')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('notes-group-b:1')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('notes-group-l:lesson-a')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('groups after the first two start collapsed and can expand', (
    tester,
  ) async {
    await pumpNotes(
      tester,
      notes: [
        note(1, lessonId: 'lesson-a', updated: DateTime(2026, 1, 3)),
        note(2, lessonId: 'lesson-b', updated: DateTime(2026, 1, 2)),
        note(3, lessonId: 'lesson-c', updated: DateTime(2026, 1, 1)),
      ],
    );

    expect(find.byKey(const ValueKey('lesson-note-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-3')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('notes-group-l:lesson-c')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-note-3')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'search matches title, body, quote, lesson titles and reference',
    (tester) async {
      await pumpNotes(
        tester,
        notes: [
          note(1, title: 'Alpha title', body: 'plain'),
          note(2, body: 'Beta body'),
          note(3, body: 'Gamma', lessonTitle: 'Delta lesson'),
          note(
            4,
            body: 'Epsilon',
            lessonTitle: 'Lesson',
            lessonTitleAm: 'ኤፍ ትምህርት',
          ),
          bibleNote(5, reference: 'Genesis 1:1 (NABRE)'),
        ],
      );

      Future<void> search(String text) async {
        await tester.enterText(
          find.byKey(const ValueKey('notes-search-field')),
          text,
        );
        await tester.pumpAndSettle();
      }

      await search('alpha');
      expect(find.byKey(const ValueKey('lesson-note-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('lesson-note-2')), findsNothing);
      expect(find.text('1 note'), findsOneWidget);

      await search('delta');
      expect(find.byKey(const ValueKey('lesson-note-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('lesson-note-1')), findsNothing);

      await search('ኤፍ');
      expect(find.byKey(const ValueKey('lesson-note-4')), findsOneWidget);

      await search('genesis');
      expect(find.byKey(const ValueKey('lesson-note-5')), findsOneWidget);

      await search('quote 2');
      expect(find.byKey(const ValueKey('lesson-note-2')), findsOneWidget);

      await search('zzz-nothing');
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l10n.notesNoResultsTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('search expands collapsed groups with matches', (tester) async {
    await pumpNotes(
      tester,
      notes: [
        note(1, lessonId: 'lesson-a', updated: DateTime(2026, 1, 3)),
        note(2, lessonId: 'lesson-b', updated: DateTime(2026, 1, 2)),
        note(
          3,
          lessonId: 'lesson-c',
          body: 'Hidden match',
          updated: DateTime(2026, 1, 1),
        ),
      ],
    );
    expect(find.byKey(const ValueKey('lesson-note-3')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('notes-search-field')),
      'hidden',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lesson-note-3')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sort menu orders newest, oldest and A-Z', (tester) async {
    await pumpNotes(
      tester,
      notes: [
        note(
          1,
          title: 'Zeta',
          lessonId: 'lesson-a',
          updated: DateTime(2026, 1, 3),
        ),
        note(
          2,
          title: 'Alpha',
          lessonId: 'lesson-a',
          updated: DateTime(2026, 1, 2),
        ),
        note(
          3,
          title: 'Mid',
          lessonId: 'lesson-a',
          updated: DateTime(2026, 1, 1),
        ),
      ],
    );

    expect(topOf(tester, 1), lessThan(topOf(tester, 2)));
    expect(topOf(tester, 2), lessThan(topOf(tester, 3)));

    await tester.tap(find.byKey(const ValueKey('notes-sort-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oldest'));
    await tester.pumpAndSettle();

    expect(topOf(tester, 3), lessThan(topOf(tester, 2)));
    expect(topOf(tester, 2), lessThan(topOf(tester, 1)));

    await tester.tap(find.byKey(const ValueKey('notes-sort-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A-Z by title'));
    await tester.pumpAndSettle();

    expect(topOf(tester, 2), lessThan(topOf(tester, 3)));
    expect(topOf(tester, 3), lessThan(topOf(tester, 1)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Amharic, dark mode and 130% text scale render cleanly', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('am'));
    await pumpNotes(
      tester,
      amharic: true,
      theme: AppTheme.darkTheme,
      textScale: 1.3,
      notes: [
        note(1, lessonId: 'lesson-a', lessonTitleAm: 'ትምህርት አንድ'),
        bibleNote(2, book: 'ዘፍጥረት'),
      ],
    );

    expect(find.text('${l10n.notesFilterAll} 2'), findsOneWidget);
    expect(find.text('${l10n.notesFilterBible} 1'), findsOneWidget);
    expect(find.text(l10n.notesSearchHint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
