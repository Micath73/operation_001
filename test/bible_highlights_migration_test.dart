import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/db_helper.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _dbFile = 'prayers_highlights_migration_test.db';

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

  Future<void> createV8Database() async {
    final old = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 8,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE favorite_quotes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              text TEXT NOT NULL UNIQUE,
              author TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE lesson_notes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              lesson_id TEXT NOT NULL,
              lesson_title TEXT NOT NULL,
              lesson_title_am TEXT,
              block_index INTEGER,
              quoted_text TEXT,
              body TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              title TEXT,
              source_type TEXT NOT NULL DEFAULT 'lesson',
              bible_book_id TEXT,
              bible_book_name TEXT,
              bible_chapter INTEGER,
              verse_start INTEGER,
              verse_end INTEGER,
              bible_translation TEXT,
              reference_label TEXT
            )
          ''');
        },
      ),
    );
    await old.insert('favorite_quotes', {
      'text': 'The Lord is my shepherd.',
      'author': 'Psalm 23:1 (Douay-Rheims)',
    });
    await old.insert('lesson_notes', {
      'lesson_id': 'assets/json/lessons/trinity.json',
      'lesson_title': 'The Trinity',
      'title': 'Kept title',
      'body': 'Kept reflection',
      'source_type': 'lesson',
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-02T00:00:00.000',
    });
    await old.close();
  }

  test(
    'v8 to v9 migration adds bible_highlights without losing data',
    () async {
      await createV8Database();

      expect(await DatabaseHelper.instance.getBibleHighlights('1', 1), isEmpty);
      final quotes = await DatabaseHelper.instance.getFavoriteQuotes();
      expect(quotes, hasLength(1));
      final notes = await DatabaseHelper.instance.getLessonNotes();
      expect(notes, hasLength(1));
      expect(notes.single['title'], 'Kept title');
      expect(notes.single['body'], 'Kept reflection');

      await DatabaseHelper.instance.setBibleHighlights(
        bookId: '1',
        chapter: 1,
        verses: [2, 3],
        colorKey: 'gold',
      );
      expect(await DatabaseHelper.instance.getBibleHighlights('1', 1), {
        2: 'gold',
        3: 'gold',
      });

      // Overwrite a single verse and remove another.
      await DatabaseHelper.instance.setBibleHighlights(
        bookId: '1',
        chapter: 1,
        verses: [2],
        colorKey: 'sage',
      );
      await DatabaseHelper.instance.removeBibleHighlights(
        bookId: '1',
        chapter: 1,
        verses: [3],
      );
      expect(await DatabaseHelper.instance.getBibleHighlights('1', 1), {
        2: 'sage',
      });

      // Different chapters/books stay independent.
      expect(await DatabaseHelper.instance.getBibleHighlights('1', 2), isEmpty);
      expect(await DatabaseHelper.instance.getBibleHighlights('2', 1), isEmpty);
    },
  );
}
