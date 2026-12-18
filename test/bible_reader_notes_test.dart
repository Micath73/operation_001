import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/controllers/bible_navigation_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/note_editor_sheet.dart';

class _FakeRepository extends LessonNoteRepository {
  final List<LessonNote> stored = <LessonNote>[];
  var _nextId = 1;

  @override
  bool get isLoaded => true;

  @override
  List<LessonNote> get notes => List<LessonNote>.unmodifiable(stored);

  @override
  Future<void> load({bool force = false}) async {}

  @override
  Future<LessonNote> addNote({
    required String lessonId,
    required String lessonTitle,
    String? lessonTitleAm,
    int? blockIndex,
    String? quotedText,
    required String body,
    String? title,
    String sourceType = NoteSource.lesson,
    String? bibleBookId,
    String? bibleBookName,
    int? bibleChapter,
    int? verseStart,
    int? verseEnd,
    String? bibleTranslation,
    String? referenceLabel,
  }) async {
    final now = DateTime(2026, 1, 1);
    final note = LessonNote(
      id: _nextId++,
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      blockIndex: blockIndex,
      quotedText: quotedText,
      body: body.trim(),
      title: (title?.trim().isEmpty ?? true) ? null : title!.trim(),
      sourceType: sourceType,
      bibleBookId: bibleBookId,
      bibleBookName: bibleBookName,
      bibleChapter: bibleChapter,
      verseStart: verseStart,
      verseEnd: verseEnd,
      bibleTranslation: bibleTranslation,
      referenceLabel: referenceLabel,
      createdAt: now,
      updatedAt: now,
    );
    stored.add(note);
    notifyListeners();
    return note;
  }

  @override
  Future<LessonNote?> updateNoteContent(
    LessonNote note, {
    String? title,
    String? body,
  }) async {
    final nextTitle = (title?.trim().isEmpty ?? true) ? null : title!.trim();
    final updated = note.copyWith(
      title: nextTitle,
      clearTitle: nextTitle == null,
      body: (body ?? note.body).trim(),
      updatedAt: DateTime(2026, 1, 1, 0, 1),
    );
    final index = stored.indexWhere((item) => item.id == note.id);
    if (index >= 0) stored[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<LessonNote?> updateNoteBody(LessonNote note, String body) async {
    final updated = note.copyWith(
      body: body.trim(),
      updatedAt: DateTime(2026, 1, 1, 0, 1),
    );
    final index = stored.indexWhere((item) => item.id == note.id);
    if (index >= 0) stored[index] = updated;
    notifyListeners();
    return updated;
  }
}

const _context = BibleNoteContext(
  bookId: '1',
  bookName: 'Genesis',
  chapter: 1,
  verseStart: 1,
  verseEnd: 2,
  translation: 'Douay-Rheims',
  referenceLabel: 'Genesis 1:1-2 (Douay-Rheims)',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget host(
    LessonNoteRepository repository, {
    VoidCallback? onViewNotes,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showNoteEditorSheet(
              context,
              repository: repository,
              lessonId: 'bible:1:1:1',
              lessonTitle: 'Genesis',
              quotedText: '1  In the beginning...\n2  And the earth...',
              sourceType: NoteSource.bible,
              referenceLabel: _context.referenceLabel,
              bibleContext: _context,
              onOpenLesson: () {},
              onViewNotes: onViewNotes,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  testWidgets('Bible note editor stores every verse field from context', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(host(repository));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Open verse'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('note-title-field')),
      'Creation',
    );
    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'God made the heavens.',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    final note = repository.stored.single;
    expect(note.sourceType, NoteSource.bible);
    expect(note.title, 'Creation');
    expect(note.bibleBookId, '1');
    expect(note.bibleBookName, 'Genesis');
    expect(note.bibleChapter, 1);
    expect(note.verseStart, 1);
    expect(note.verseEnd, 2);
    expect(note.bibleTranslation, 'Douay-Rheims');
    expect(note.referenceLabel, 'Genesis 1:1-2 (Douay-Rheims)');
    expect(tester.takeException(), isNull);
  });

  testWidgets('saving a Bible note offers View notes', (tester) async {
    final repository = _FakeRepository();
    var viewed = 0;
    await tester.pumpWidget(host(repository, onViewNotes: () => viewed++));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'A reflection.',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.viewAction), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-toast-action')));
    await tester.pumpAndSettle();
    expect(viewed, 1);
    expect(tester.takeException(), isNull);
  });

  test('notesForBibleReference matches overlapping ranges only', () {
    final repository = LessonNoteRepository.instance;
    LessonNote note({
      required int start,
      required int end,
      String book = '1',
      int chapter = 1,
    }) {
      return LessonNote(
        id: start,
        lessonId: 'bible:$book:$chapter:$start',
        lessonTitle: 'Genesis',
        body: 'note $start',
        sourceType: NoteSource.bible,
        bibleBookId: book,
        bibleBookName: 'Genesis',
        bibleChapter: chapter,
        verseStart: start,
        verseEnd: end,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
    }

    repository.debugSeed([
      note(start: 2, end: 3),
      note(start: 5, end: 5),
      note(start: 1, end: 1, book: '2'),
      note(start: 1, end: 1, chapter: 2),
    ]);

    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1, verse: 2),
      hasLength(1),
    );
    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1, verse: 3),
      hasLength(1),
    );
    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1, verse: 4),
      isEmpty,
    );
    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1),
      hasLength(2),
    );
  });

  test('navigation controller delivers a pending location once', () {
    final controller = BibleNavigationController.instance..reset();
    expect(controller.pending, isNull);

    controller.request(
      const BibleLocation(
        bookName: 'Genesis',
        chapter: 2,
        verseStart: 2,
        translation: 'Douay-Rheims',
      ),
    );
    expect(controller.pending, isNotNull);

    final consumed = controller.consume();
    expect(consumed?.chapter, 2);
    expect(consumed?.verseStart, 2);
    expect(controller.pending, isNull);
    expect(controller.consume(), isNull);

    controller.reset();
  });
}
