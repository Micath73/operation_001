import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/db_helper.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _dbFile = 'prayers_migration_test.db';

/// The exact lesson_notes shape shipped in database version 7.
const _v7LessonNotesSchema = '''
  CREATE TABLE lesson_notes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lesson_id TEXT NOT NULL,
    lesson_title TEXT NOT NULL,
    lesson_title_am TEXT,
    block_index INTEGER,
    quoted_text TEXT,
    body TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  )
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String dbPath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.databaseFileNameOverride = _dbFile;
    dbPath = p.join(await getDatabasesPath(), _dbFile);
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseFileNameOverride = null;
  });

  setUp(() async {
    await DatabaseHelper.instance.close();
    if (File(dbPath).existsSync()) File(dbPath).deleteSync();
  });

  Future<void> createV7DatabaseWithOldRows() async {
    final old = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 7,
        onCreate: (db, version) async {
          await db.execute(_v7LessonNotesSchema);
        },
      ),
    );
    await old.insert('lesson_notes', {
      'lesson_id': 'assets/json/lessons/trinity.json',
      'lesson_title': 'The Trinity',
      'lesson_title_am': 'ቅድስት ሥላሴ',
      'block_index': 3,
      'quoted_text': 'In the beginning',
      'body': 'Old reflection',
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-02T00:00:00.000',
    });
    await old.insert('lesson_notes', {
      'lesson_id': 'assets/json/lessons/creed.json',
      'lesson_title': 'Creed',
      'body': 'Second old note',
      'created_at': '2025-01-03T00:00:00.000',
      'updated_at': '2025-01-03T00:00:00.000',
    });
    await old.close();
  }

  test(
    'v7 rows migrate to v8 intact, with null titles and lesson source',
    () async {
      await createV7DatabaseWithOldRows();

      final rows = await DatabaseHelper.instance.getLessonNotes();
      expect(rows, hasLength(2));

      final trinity = rows.firstWhere(
        (row) => row['lesson_id'] == 'assets/json/lessons/trinity.json',
      );
      expect(trinity['lesson_title'], 'The Trinity');
      expect(trinity['lesson_title_am'], 'ቅድስት ሥላሴ');
      expect(trinity['block_index'], 3);
      expect(trinity['quoted_text'], 'In the beginning');
      expect(trinity['body'], 'Old reflection');
      expect(trinity['created_at'], '2025-01-01T00:00:00.000');
      // New columns default safely for pre-v8 rows.
      expect(trinity['title'], isNull);
      expect(trinity['source_type'], 'lesson');
      expect(trinity['bible_book_id'], isNull);
      expect(trinity['bible_chapter'], isNull);
      expect(trinity['reference_label'], isNull);

      final byLesson = await DatabaseHelper.instance.getLessonNotesByLesson(
        'assets/json/lessons/trinity.json',
      );
      expect(byLesson, hasLength(1));
      expect(byLesson.single['body'], 'Old reflection');
    },
  );

  test('v8 supports Bible notes and reruns without duplicating rows', () async {
    await createV7DatabaseWithOldRows();

    final db = await DatabaseHelper.instance.database;
    await db.insert('lesson_notes', {
      'lesson_id': 'bible:1:1:1-3',
      'lesson_title': 'Genesis',
      'source_type': 'bible',
      'bible_book_id': '1',
      'bible_book_name': 'Genesis',
      'bible_chapter': 1,
      'verse_start': 1,
      'verse_end': 3,
      'bible_translation': 'NABRE',
      'reference_label': 'Genesis 1:1-3 (NABRE)',
      'body': 'Creation reflection',
      'created_at': '2025-02-01T00:00:00.000',
      'updated_at': '2025-02-01T00:00:00.000',
    });

    final matching = await DatabaseHelper.instance
        .getLessonNotesByBibleReference(bookId: '1', chapter: 1, verse: 2);
    expect(matching, hasLength(1));
    expect(matching.single['reference_label'], 'Genesis 1:1-3 (NABRE)');

    final outside = await DatabaseHelper.instance
        .getLessonNotesByBibleReference(bookId: '1', chapter: 1, verse: 9);
    expect(outside, isEmpty);

    // Closing and reopening must not re-run the ALTER migration.
    await DatabaseHelper.instance.close();
    final reopened = await DatabaseHelper.instance.getLessonNotes();
    expect(reopened, hasLength(3));
  });
}
