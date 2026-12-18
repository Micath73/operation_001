import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/lesson_notes_sheet.dart';

const _lessonId = 'assets/json/lessons/lesson_one.json';

class _FakeLessonNoteRepository extends LessonNoteRepository {
  final List<LessonNote> stored = <LessonNote>[];
  var _nextId = 1;
  var _clock = DateTime(2026, 1, 1);

  @override
  bool get isLoaded => true;

  @override
  List<LessonNote> get notes => List<LessonNote>.unmodifiable(stored);

  @override
  Future<void> load({bool force = false}) async {}

  void seed(Iterable<LessonNote> notes) {
    stored.addAll(notes);
    _nextId = stored.fold<int>(1, (max, note) {
      final id = note.id ?? 0;
      return id >= max ? id + 1 : max;
    });
  }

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
    _clock = _clock.add(const Duration(minutes: 1));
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
      createdAt: _clock,
      updatedAt: _clock,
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
      updatedAt: _clock.add(const Duration(minutes: 1)),
    );
    _clock = updated.updatedAt;
    final index = stored.indexWhere((item) => item.id == note.id);
    if (index >= 0) stored[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<LessonNote?> updateNoteBody(LessonNote note, String body) async {
    final updated = note.copyWith(
      body: body.trim(),
      updatedAt: _clock.add(const Duration(minutes: 1)),
    );
    _clock = updated.updatedAt;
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

LessonNote _note(int id, String body, {int offset = 0}) {
  final time = DateTime(2026, 1, 1).add(Duration(minutes: offset));
  return LessonNote(
    id: id,
    lessonId: _lessonId,
    lessonTitle: 'Lesson One',
    blockIndex: 2,
    quotedText: 'Quoted passage',
    body: body,
    createdAt: time,
    updatedAt: time,
  );
}

Widget _host(
  _FakeLessonNoteRepository repository, {
  bool startNew = false,
  bool dark = false,
  double textScale = 1,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showLessonNotesSheet(
            context,
            repository: repository,
            lessonId: _lessonId,
            lessonTitle: 'Lesson One',
            startNew: startNew,
          ),
          child: const Text('open notes'),
        ),
      ),
    ),
  );
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text('open notes'));
  await tester.pumpAndSettle();
}

String _fieldText(WidgetTester tester) {
  final field = tester.widget<TextField>(
    find.byKey(const ValueKey('lesson-note-field')),
  );
  return field.controller?.text ?? '';
}

Future<void> _tapDone(WidgetTester tester) async {
  final done = find.byKey(const ValueKey('lesson-note-done'));
  await tester.ensureVisible(done);
  await tester.tap(done);
  await tester.pumpAndSettle();
}

Future<void> _scrollSheetTo(WidgetTester tester, Finder target) async {
  final scrollable = find
      .descendant(
        of: find.byKey(const ValueKey('lesson-notes-sheet')),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 180, scrollable: scrollable);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('saving A then starting B leaves the editor blank', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(_host(repository, startNew: true));
    await _openSheet(tester);

    await tester.enterText(
      find.byKey(const ValueKey('lesson-note-field')),
      'Note A',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await _tapDone(tester);

    expect(repository.stored, hasLength(1));
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-notes-new')));
    await tester.pumpAndSettle();

    expect(_fieldText(tester), isEmpty);
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('lesson-note-field')),
      'Note B',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await _tapDone(tester);

    expect(repository.stored, hasLength(2));
    expect(repository.stored.map((note) => note.body), ['Note A', 'Note B']);
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-card-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping A edits A and keeps B listed below', (tester) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'Note A'), _note(2, 'Note B', offset: 1)]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    expect(find.byKey(const ValueKey('lesson-note-field')), findsNothing);
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-card-2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-note-card-1')));
    await tester.pumpAndSettle();

    expect(_fieldText(tester), 'Note A');
    expect(find.text('Edit note'), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsNothing);
    await _scrollSheetTo(
      tester,
      find.byKey(const ValueKey('lesson-note-card-2')),
    );
    expect(find.byKey(const ValueKey('lesson-note-card-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swipe delete can be undone', (tester) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'Note A'), _note(2, 'Note B', offset: 1)]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    await tester.drag(
      find.byKey(const ValueKey('lesson-note-card-1')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(2));
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('autosave creates one row and updates that same row', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(_host(repository, startNew: true));
    await _openSheet(tester);

    await tester.enterText(
      find.byKey(const ValueKey('lesson-note-field')),
      'First draft',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(repository.stored, hasLength(1));
    final id = repository.stored.single.id;

    await tester.enterText(
      find.byKey(const ValueKey('lesson-note-field')),
      'Updated draft',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.id, id);
    expect(repository.stored.single.body, 'Updated draft');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a blank new note is never saved', (tester) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(_host(repository, startNew: true));
    await _openSheet(tester);
    await _tapDone(tester);

    expect(repository.stored, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clearing an existing note deletes its row', (tester) async {
    final repository = _FakeLessonNoteRepository()..seed([_note(1, 'Note A')]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('lesson-note-card-1')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('lesson-note-field')), '');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(repository.stored, isEmpty);

    await _tapDone(tester);
    expect(repository.stored, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme and large text do not overflow the sheet', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'First note'), _note(2, 'Second note')]);
    await tester.pumpWidget(_host(repository, dark: true, textScale: 1.6));
    await _openSheet(tester);

    final card = find.byKey(const ValueKey('lesson-note-card-2'));
    await _scrollSheetTo(tester, card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.text('Edit note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short and long note cards share the full list width', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([
        _note(1, 'One'),
        _note(2, 'A much longer note ' * 12, offset: 1),
      ]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    final shortCard = find.byKey(const ValueKey('lesson-note-card-1'));
    final shortSize = tester.getSize(shortCard);
    await _scrollSheetTo(
      tester,
      find.byKey(const ValueKey('lesson-note-card-2')),
    );
    final longSize = tester.getSize(
      find.byKey(const ValueKey('lesson-note-card-2')),
    );

    expect(shortSize.width, longSize.width);
    expect(shortSize.width, greaterThan(500));
    expect(shortSize.height, greaterThanOrEqualTo(80));
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit button opens the matching note in the inline editor', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'First note'), _note(2, 'Second note', offset: 1)]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    final edit = find.byKey(const ValueKey('lesson-note-edit-1'));
    await _scrollSheetTo(tester, edit);
    expect(tester.getSize(edit), const Size(40, 40));
    await tester.tap(edit);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lesson-note-editor')), findsOneWidget);
    expect(_fieldText(tester), 'First note');
    expect(find.text('Edit note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('delete button removes immediately and Undo restores', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'Delete me')]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    final delete = find.byKey(const ValueKey('lesson-note-delete-1'));
    expect(tester.getSize(delete), const Size(40, 40));
    await tester.tap(delete);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.stored, isEmpty);
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsNothing);
    expect(find.byKey(const ValueKey('lesson-note-editor')), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(repository.stored, hasLength(1));
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Amharic dark mode at 130% shows localized card actions', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([_note(1, 'First note')]);
    await tester.pumpWidget(
      _host(repository, dark: true, textScale: 1.3, locale: const Locale('am')),
    );
    await _openSheet(tester);

    expect(find.byTooltip('ማስታወሻ አርትዕ'), findsOneWidget);
    expect(find.byTooltip('አጥፋ'), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-edit-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-delete-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lesson note editor has an optional Title that saves', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository();
    await tester.pumpWidget(_host(repository, startNew: true));
    await _openSheet(tester);

    final titleField = find.byKey(const ValueKey('lesson-note-title-field'));
    expect(titleField, findsOneWidget);

    await tester.enterText(titleField, 'Morning Reflection');
    await tester.enterText(
      find.byKey(const ValueKey('lesson-note-field')),
      'Body under the title',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await _tapDone(tester);

    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.title, 'Morning Reflection');
    expect(repository.stored.single.body, 'Body under the title');
    expect(find.text('Morning Reflection'), findsOneWidget);
    expect(find.text('Body under the title'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing a titled note prefills the Title field', (
    tester,
  ) async {
    final repository = _FakeLessonNoteRepository()
      ..seed([
        LessonNote(
          id: 1,
          lessonId: _lessonId,
          lessonTitle: 'Lesson One',
          blockIndex: 2,
          body: 'Existing body',
          title: 'Existing title',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      ]);
    await tester.pumpWidget(_host(repository));
    await _openSheet(tester);

    await tester.tap(find.byKey(const ValueKey('lesson-note-card-1')));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('lesson-note-title-field')),
    );
    expect(field.controller?.text, 'Existing title');
    expect(tester.takeException(), isNull);
  });
}
