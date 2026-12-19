import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/note_editor_sheet.dart';

class _FakeLessonNoteRepository extends LessonNoteRepository {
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
      lessonTitleAm: lessonTitleAm,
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

  @override
  Future<LessonNote?> deleteNote(int id) async {
    final index = stored.indexWhere((item) => item.id == id);
    final removed = index >= 0 ? stored.removeAt(index) : null;
    notifyListeners();
    return removed;
  }

  @override
  Future<void> restoreNote(LessonNote note) async {
    if (stored.any((item) => item.id == note.id)) return;
    stored.add(note);
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget host(
    _FakeLessonNoteRepository repository, {
    LessonNote? existing,
    String sourceType = NoteSource.lesson,
    VoidCallback? onOpenLesson,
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
              lessonId: 'assets/json/lessons/lesson_one.json',
              lessonTitle: 'Lesson One',
              blockIndex: 4,
              quotedText: 'Quoted passage',
              sourceType: sourceType,
              existing: existing,
              onOpenLesson: onOpenLesson,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  testWidgets('typing autosaves a block note before Done', (tester) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(host(repository));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'Auto saved reflection',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.body, 'Auto saved reflection');
    expect(repository.stored.single.blockIndex, 4);
    expect(repository.stored.single.quotedText, 'Quoted passage');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(find.text('Note saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing an existing note updates it without duplicating', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    final existing = LessonNote(
      id: 42,
      lessonId: 'assets/json/lessons/lesson_one.json',
      lessonTitle: 'Lesson One',
      blockIndex: 4,
      quotedText: 'Quoted passage',
      body: 'Old draft',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    repository.stored.add(existing);
    await tester.pumpWidget(host(repository, existing: existing));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'Updated draft',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.id, 42);
    expect(repository.stored.single.body, 'Updated draft');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Note updated'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleting an edited note does not recreate it on dispose', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    final existing = LessonNote(
      id: 42,
      lessonId: 'assets/json/lessons/lesson_one.json',
      lessonTitle: 'Lesson One',
      blockIndex: 4,
      quotedText: 'Quoted passage',
      body: 'Old draft',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    repository.stored.add(existing);
    await tester.pumpWidget(host(repository, existing: existing));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'Changed draft',
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete').last);
    await tester.pumpAndSettle();

    expect(repository.stored, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleting an edited note offers Undo that restores it', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    final existing = LessonNote(
      id: 42,
      lessonId: 'assets/json/lessons/lesson_one.json',
      lessonTitle: 'Lesson One',
      blockIndex: 4,
      quotedText: 'Quoted passage',
      body: 'Old draft',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    repository.stored.add(existing);
    await tester.pumpWidget(host(repository, existing: existing));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete').last);
    await tester.pumpAndSettle();

    expect(repository.stored, isEmpty);
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app-toast-action')));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.id, 42);
    expect(repository.stored.single.body, 'Old draft');
    expect(tester.takeException(), isNull);
  });

  testWidgets('title and body autosave together and clear independently', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(host(repository));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('note-title-field')),
      'My Title',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    final id = repository.stored.single.id;
    expect(repository.stored.single.title, 'My Title');
    expect(repository.stored.single.body, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('note-body-field')),
      'Body text',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.id, id);
    expect(repository.stored.single.title, 'My Title');
    expect(repository.stored.single.body, 'Body text');

    // A note with only a title is not empty, so clearing the body keeps it.
    await tester.enterText(find.byKey(const ValueKey('note-body-field')), '');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.title, 'My Title');
    expect(repository.stored.single.body, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('source button says Open lesson for lesson notes', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(host(repository, onOpenLesson: () {}));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Open lesson'), findsOneWidget);
    expect(find.text('Open verse'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('source button says Open verse for Bible notes', (tester) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(
      host(repository, sourceType: NoteSource.bible, onOpenLesson: () {}),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Open verse'), findsOneWidget);
    expect(find.text('Open lesson'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
