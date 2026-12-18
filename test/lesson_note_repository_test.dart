import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/db_helper.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instance.deleteAllLessonNotes();
  });

  LessonNoteRepository newRepository() => LessonNoteRepository();

  test('add persists a note and reloads it from disk', () async {
    final repository = newRepository();
    await repository.load();

    final longQuote = 'q' * 200;
    final saved = await repository.addNote(
      lessonId: 'assets/json/lessons/trinity.json',
      lessonTitle: 'Holy Trinity',
      lessonTitleAm: 'ቅድስት ሥላሴ',
      blockIndex: null,
      quotedText: longQuote,
      body: '  A reflection  ',
    );

    expect(saved.id, isNotNull);
    expect(saved.body, 'A reflection');
    expect(saved.quotedText?.length, 160);
    expect(saved.isWholeLesson, isTrue);
    expect(repository.notes, hasLength(1));

    await DatabaseHelper.instance.close();
    final reloaded = newRepository();
    await reloaded.load();

    expect(reloaded.notes, hasLength(1));
    final restored = reloaded.notes.single;
    expect(restored.lessonId, 'assets/json/lessons/trinity.json');
    expect(restored.lessonTitle, 'Holy Trinity');
    expect(restored.lessonTitleAm, 'ቅድስት ሥላሴ');
    expect(restored.body, 'A reflection');
    expect(restored.quotedText, 'q' * 160);
  });

  test('edit updates the body and keeps a single row after reload', () async {
    final repository = newRepository();
    await repository.load();
    final saved = await repository.addNote(
      lessonId: 'assets/json/lessons/trinity.json',
      lessonTitle: 'Holy Trinity',
      body: 'First draft',
    );

    final updated = await repository.updateNoteBody(saved, 'Second draft');
    expect(updated, isNotNull);
    expect(updated!.body, 'Second draft');
    expect(repository.notes, hasLength(1));

    await DatabaseHelper.instance.close();
    final reloaded = newRepository();
    await reloaded.load();

    expect(reloaded.notes, hasLength(1));
    expect(reloaded.notes.single.body, 'Second draft');
    expect(reloaded.notes.single.id, saved.id);
  });

  test('delete removes the note and restores through undo payload', () async {
    final repository = newRepository();
    await repository.load();
    final saved = await repository.addNote(
      lessonId: 'assets/json/lessons/trinity.json',
      lessonTitle: 'Holy Trinity',
      body: 'To be deleted',
    );

    final removed = await repository.deleteNote(saved.id!);
    expect(removed, isNotNull);
    expect(repository.notes, isEmpty);

    await repository.restoreNote(removed!);
    expect(repository.notes, hasLength(1));
    expect(repository.notes.single.body, 'To be deleted');

    await DatabaseHelper.instance.close();
    final reloaded = newRepository();
    await reloaded.load();
    expect(reloaded.notes, hasLength(1));
    expect(reloaded.notes.single.body, 'To be deleted');
  });

  test('wholeLessonNote ignores paragraph notes', () async {
    final repository = newRepository();
    await repository.load();
    await repository.addNote(
      lessonId: 'lesson-a',
      lessonTitle: 'Lesson A',
      blockIndex: 3,
      quotedText: 'Snippet',
      body: 'Paragraph note',
    );
    final whole = await repository.addNote(
      lessonId: 'lesson-a',
      lessonTitle: 'Lesson A',
      body: 'Whole note',
    );

    expect(repository.wholeLessonNote('lesson-a')?.id, whole.id);
    expect(repository.wholeLessonNote('missing'), isNull);
  });

  test('title is saved, edited and cleared across reloads', () async {
    final repository = newRepository();
    await repository.load();
    final saved = await repository.addNote(
      lessonId: 'lesson-a',
      lessonTitle: 'Lesson A',
      title: '  Grace  ',
      body: 'First draft',
    );
    expect(saved.title, 'Grace');
    expect(saved.hasTitle, isTrue);
    expect(saved.headline, 'Grace');

    await DatabaseHelper.instance.close();
    final reloaded = newRepository();
    await reloaded.load();
    expect(reloaded.notes.single.title, 'Grace');

    final edited = await reloaded.updateNoteContent(
      reloaded.notes.single,
      title: 'Mercy',
      body: 'Second draft',
    );
    expect(edited!.title, 'Mercy');
    expect(edited.body, 'Second draft');

    final cleared = await reloaded.updateNoteContent(
      reloaded.notes.single,
      title: '   ',
    );
    expect(cleared!.title, isNull);
    expect(cleared.hasTitle, isFalse);
  });

  test('bible notes store reference fields and can be queried', () async {
    final repository = newRepository();
    await repository.load();
    await repository.addNote(
      lessonId: 'bible:1:1:2',
      lessonTitle: 'Genesis',
      body: 'Bible reflection',
      sourceType: NoteSource.bible,
      bibleBookId: '1',
      bibleBookName: 'Genesis',
      bibleChapter: 1,
      verseStart: 2,
      verseEnd: 4,
      bibleTranslation: 'NABRE',
      referenceLabel: 'Genesis 1:2-4 (NABRE)',
    );

    final note = repository.notes.single;
    expect(note.isBible, isTrue);
    expect(note.verseEnd, 4);
    expect(note.referenceDisplay, 'Genesis 1:2-4 (NABRE)');
    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1, verse: 3),
      hasLength(1),
    );
    expect(
      repository.notesForBibleReference(bookId: '1', chapter: 1, verse: 5),
      isEmpty,
    );
    expect(repository.notesForLesson('bible:1:1:2'), hasLength(1));
    expect(repository.notesForLesson('missing'), isEmpty);
  });

  test('watchNotes emits the current list and subsequent changes', () async {
    final repository = newRepository();
    await repository.load();

    final events = <List<LessonNote>>[];
    final subscription = repository.watchNotes().listen(events.add);
    await Future<void>.delayed(Duration.zero);

    await repository.addNote(
      lessonId: 'lesson-a',
      lessonTitle: 'Lesson A',
      body: 'Watched',
    );
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(events.first, isEmpty);
    expect(events.last, hasLength(1));
    expect(events.last.single.body, 'Watched');
  });
}
