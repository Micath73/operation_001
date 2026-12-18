import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'prayer_type.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  /// Test hook: when set, the helper opens this file name instead of the app's
  /// `prayers.db`, so parallel test isolates never share one sqlite file.
  static String? databaseFileNameOverride;

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('prayers.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, databaseFileNameOverride ?? filePath);

    return await openDatabase(
      path,
      version: 9, // Current DB version
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE prayer_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        prayer_type TEXT NOT NULL,
        prayer_name TEXT NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE intentions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        intention TEXT NOT NULL,
        is_answered INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await _createReadingsTable(db);
    await _createNovenaProgressTable(db);
    await _createFavoriteQuotesTable(db);
    await _createLessonNotesTable(db);
    await _createBibleHighlightsTable(db);
    await _createIndexes(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createReadingsTable(db);
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE readings ADD COLUMN gospelAcclamation TEXT',
      );
    }
    if (oldVersion < 4) {
      await _createNovenaProgressTable(db);
    }
    if (oldVersion < 5) {
      await _createIndexes(db);
    }
    if (oldVersion < 6) {
      await _createFavoriteQuotesTable(db);
    }
    if (oldVersion < 7) {
      await _createLessonNotesTable(db);
    }
    // Version 7 introduced lesson_notes; version 8 enriches them with an
    // optional title, a source discriminator and Bible reference fields.
    // Only the v7 -> v8 path needs the ALTERs: a v<7 database just received
    // the current table shape from _createLessonNotesTable above.
    if (oldVersion >= 7 && oldVersion < 8) {
      await _upgradeLessonNotesToV8(db);
    }
    // Version 9 adds verse highlights in a brand-new table only; existing
    // notes, bookmarks and prayer data are left untouched.
    if (oldVersion < 9) {
      await _createBibleHighlightsTable(db);
    }
  }

  Future<void> _upgradeLessonNotesToV8(Database db) async {
    const columns = <String, String>{
      'title': 'TEXT',
      'source_type': "TEXT NOT NULL DEFAULT 'lesson'",
      'bible_book_id': 'TEXT',
      'bible_book_name': 'TEXT',
      'bible_chapter': 'INTEGER',
      'verse_start': 'INTEGER',
      'verse_end': 'INTEGER',
      'bible_translation': 'TEXT',
      'reference_label': 'TEXT',
    };
    for (final entry in columns.entries) {
      await db.execute(
        'ALTER TABLE lesson_notes ADD COLUMN ${entry.key} ${entry.value}',
      );
    }
    await _createLessonNotesIndexes(db);
  }

  Future<void> _createIndexes(Database db) async {
    // Accelerates novena query filtering and title lookups
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_novena_title_completed 
      ON novena_progress(novena_title, is_completed)
    ''');

    // Accelerates streak calculation and log filtering
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_prayer_logs_completed_at 
      ON prayer_logs(completed_at)
    ''');

  }

  Future<void> _createLessonNotesIndexes(Database db) async {
    // Accelerates per-lesson note lookups and note ordering
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_lesson_notes_lesson
      ON lesson_notes(lesson_id, updated_at)
    ''');

    // Accelerates Bible-reference lookups from the Notes tab.
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_lesson_notes_bible
      ON lesson_notes(bible_book_id, bible_chapter, verse_start)
    ''');
  }

  Future<void> _createReadingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE readings (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        liturgicalTitle TEXT NOT NULL,
        liturgicalColor TEXT NOT NULL,
        firstReadingTitle TEXT NOT NULL,
        firstReadingText TEXT NOT NULL,
        psalmResponse TEXT NOT NULL,
        psalmText TEXT NOT NULL,
        secondReadingTitle TEXT,
        secondReadingText TEXT,
        gospelAcclamation TEXT,
        gospelTitle TEXT NOT NULL,
        gospelText TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createNovenaProgressTable(Database db) async {
    await db.execute('''
      CREATE TABLE novena_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        novena_title TEXT NOT NULL,
        day_number INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        UNIQUE(novena_title, day_number) ON CONFLICT REPLACE
      )
    ''');
  }

  Future<void> _createFavoriteQuotesTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorite_quotes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL UNIQUE,
        author TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createLessonNotesTable(Database db) async {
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
    await _createLessonNotesIndexes(db);
  }

  Future<void> _createBibleHighlightsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bible_highlights (
        book_id TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        color_key TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        PRIMARY KEY (book_id, chapter, verse)
      )
    ''');
  }

  // --- BIBLE VERSE HIGHLIGHTS ---
  // Highlights are keyed by book/chapter/verse (not translation) so they stay
  // attached to the same verse across Bible versions.

  Future<Map<int, String>> getBibleHighlights(
    String bookId,
    int chapter,
  ) async {
    final db = await instance.database;
    final rows = await db.query(
      'bible_highlights',
      columns: ['verse', 'color_key'],
      where: 'book_id = ? AND chapter = ?',
      whereArgs: [bookId, chapter],
    );
    return <int, String>{
      for (final row in rows)
        if (row['verse'] is int && row['color_key'] is String)
          row['verse'] as int: row['color_key'] as String,
    };
  }

  Future<void> setBibleHighlights({
    required String bookId,
    required int chapter,
    required Iterable<int> verses,
    required String colorKey,
  }) async {
    final db = await instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    for (final verse in verses) {
      batch.insert(
        'bible_highlights',
        {
          'book_id': bookId,
          'chapter': chapter,
          'verse': verse,
          'color_key': colorKey,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> removeBibleHighlights({
    required String bookId,
    required int chapter,
    required Iterable<int> verses,
  }) async {
    final db = await instance.database;
    final batch = db.batch();
    for (final verse in verses) {
      batch.delete(
        'bible_highlights',
        where: 'book_id = ? AND chapter = ? AND verse = ?',
        whereArgs: [bookId, chapter, verse],
      );
    }
    await batch.commit(noResult: true);
  }

  // --- LESSON NOTES METHODS ---

  Future<List<Map<String, dynamic>>> getLessonNotes() async {
    final db = await instance.database;
    return await db.query('lesson_notes', orderBy: 'updated_at DESC, id DESC');
  }

  /// All notes attached to [lessonId], newest first.
  Future<List<Map<String, dynamic>>> getLessonNotesByLesson(
    String lessonId,
  ) async {
    final db = await instance.database;
    return await db.query(
      'lesson_notes',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
      orderBy: 'updated_at DESC, id DESC',
    );
  }

  /// Notes whose saved Bible range overlaps [chapter]/[verse].
  ///
  /// When [verse] is null the whole chapter is matched. A note without an
  /// explicit verse range is treated as covering the whole chapter.
  Future<List<Map<String, dynamic>>> getLessonNotesByBibleReference({
    required String bookId,
    required int chapter,
    int? verse,
  }) async {
    final db = await instance.database;
    final where = StringBuffer(
      "source_type = 'bible' AND bible_book_id = ? AND bible_chapter = ?",
    );
    final args = <Object?>[bookId, chapter];
    if (verse != null) {
      where.write(
        ' AND (verse_start IS NULL OR verse_start <= ?)'
        ' AND (verse_end IS NULL OR verse_end >= ?)',
      );
      args
        ..add(verse)
        ..add(verse);
    }
    return await db.query(
      'lesson_notes',
      where: where.toString(),
      whereArgs: args,
      orderBy: 'updated_at DESC, id DESC',
    );
  }

  Future<int> insertLessonNote(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('lesson_notes', row);
  }

  Future<int> updateLessonNote(int id, Map<String, dynamic> values) async {
    final db = await instance.database;
    return await db.update(
      'lesson_notes',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteLessonNote(int id) async {
    final db = await instance.database;
    return await db.delete('lesson_notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllLessonNotes() async {
    final db = await instance.database;
    await db.delete('lesson_notes');
  }

  // --- FAVORITE QUOTES METHODS ---

  Future<int> insertFavoriteQuote(String text, String author) async {
    final db = await instance.database;
    return await db.insert(
      'favorite_quotes',
      {
        'text': text,
        'author': author,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> removeFavoriteQuote(String text) async {
    final db = await instance.database;
    return await db.delete(
      'favorite_quotes',
      where: 'text = ?',
      whereArgs: [text],
    );
  }

  Future<bool> isQuoteFavorite(String text) async {
    try {
      final db = await instance.database;
      final result = await db.query(
        'favorite_quotes',
        where: 'text = ?',
        whereArgs: [text],
      );
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getFavoriteQuotes() async {
    final db = await instance.database;
    return await db.query('favorite_quotes', orderBy: 'id DESC');
  }

  // --- OPTIMIZED NOVENA PROGRESS METHODS ---

  /// Toggle or update completion status for a day
  Future<void> setNovenaDayCompletion({
    required String novenaTitle,
    required int dayNumber,
    required bool isCompleted,
  }) async {
    final db = await instance.database;
    await db.insert(
      'novena_progress',
      {
        'novena_title': novenaTitle,
        'day_number': dayNumber,
        'is_completed': isCompleted ? 1 : 0,
        'completed_at': isCompleted ? DateTime.now().toIso8601String() : null,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (isCompleted) {
      await logPrayerCompletion(
        prayerType: 'Novena',
        prayerName: '$novenaTitle - Day $dayNumber',
      );
    }
  }

  /// Check if a specific day is completed
  Future<bool> isNovenaDayCompleted(String novenaTitle, int dayNumber) async {
    final db = await instance.database;
    final maps = await db.query(
      'novena_progress',
      columns: ['is_completed'],
      where: 'LOWER(novena_title) = LOWER(?) AND day_number = ?',
      whereArgs: [novenaTitle.trim(), dayNumber],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return (maps.first['is_completed'] as int) == 1;
    }
    return false;
  }

  /// Get set of completed day numbers
  Future<Set<int>> getCompletedDaysForNovena(String novenaTitle) async {
    final db = await instance.database;
    final maps = await db.query(
      'novena_progress',
      columns: ['day_number'],
      where: 'LOWER(novena_title) = LOWER(?) AND is_completed = 1',
      whereArgs: [novenaTitle.trim()],
    );

    return maps.map((row) => row['day_number'] as int).toSet();
  }

  /// Get total completed days (e.g., 4 out of 9)
  Future<int> getNovenaCompletedCount(String novenaTitle) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM novena_progress WHERE LOWER(novena_title) = LOWER(?) AND is_completed = 1',
      [novenaTitle.trim()],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Fetches titles of novenas that have at least one completed day
  Future<List<String>> getActiveNovenaTitles() async {
    try {
      final db = await instance.database;
      final result = await db.rawQuery(
        'SELECT DISTINCT novena_title FROM novena_progress WHERE is_completed = 1',
      );
      return result.map((row) => row['novena_title'] as String).toList();
    } catch (_) {
      return [];
    }
  }

  /// Fetches all IN-PROGRESS novenas in 1 single database query
  Future<List<Map<String, dynamic>>> getActiveNovenasOverview() async {
    try {
      final db = await instance.database;
      final result = await db.rawQuery('''
        SELECT 
          novena_title as title,
          SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completedDays
        FROM novena_progress
        GROUP BY novena_title
        HAVING completedDays > 0 AND completedDays < 9
      ''');

      return result.map((row) {
        return {
          'title': row['title'] as String,
          'completedDays': row['completedDays'] as int,
          'totalDays': 9,
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Fetches all FULLY completed 9-day novenas
  Future<List<Map<String, dynamic>>> getCompletedNovenasOverview() async {
    try {
      final db = await instance.database;
      final result = await db.rawQuery('''
        SELECT 
          novena_title as title,
          SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completedDays
        FROM novena_progress
        GROUP BY novena_title
        HAVING completedDays >= 9
      ''');

      return result.map((row) {
        return {
          'title': row['title'] as String,
          'completedDays': row['completedDays'] as int,
          'totalDays': 9,
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Reset novena progress and purge its prayer logs completely
  Future<int> resetNovenaProgress(String novenaTitle) async {
    final db = await instance.database;
    final cleanTitle = novenaTitle.trim();

    await db.delete(
      'prayer_logs',
      where: 'prayer_type = ? AND LOWER(prayer_name) LIKE LOWER(?)',
      whereArgs: ['Novena', '$cleanTitle - Day%'],
    );

    return await db.delete(
      'novena_progress',
      where: 'LOWER(novena_title) = LOWER(?)',
      whereArgs: [cleanTitle],
    );
  }

  /// Alias method for clearing novena progress
  Future<int> clearNovenaProgress(String novenaTitle) async {
    return await resetNovenaProgress(novenaTitle);
  }

  /// Clears ALL in-progress novenas inside a single Transaction
  Future<void> clearAllInProgressNovenas() async {
    final db = await instance.database;
    final activeList = await getActiveNovenasOverview();

    await db.transaction((txn) async {
      for (var novena in activeList) {
        final cleanTitle = (novena['title'] as String).trim();
        await txn.delete(
          'prayer_logs',
          where: 'prayer_type = ? AND LOWER(prayer_name) LIKE LOWER(?)',
          whereArgs: ['Novena', '$cleanTitle - Day%'],
        );
        await txn.delete(
          'novena_progress',
          where: 'LOWER(novena_title) = LOWER(?)',
          whereArgs: [cleanTitle],
        );
      }
    });
  }

  /// Clears ALL completed novenas inside a single Transaction
  Future<void> clearAllCompletedNovenas() async {
    final db = await instance.database;
    final completedList = await getCompletedNovenasOverview();

    await db.transaction((txn) async {
      for (var novena in completedList) {
        final cleanTitle = (novena['title'] as String).trim();
        await txn.delete(
          'prayer_logs',
          where: 'prayer_type = ? AND LOWER(prayer_name) LIKE LOWER(?)',
          whereArgs: ['Novena', '$cleanTitle - Day%'],
        );
        await txn.delete(
          'novena_progress',
          where: 'LOWER(novena_title) = LOWER(?)',
          whereArgs: [cleanTitle],
        );
      }
    });
  }

  // --- DAILY READINGS METHODS ---

  Future<int> insertReading(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert(
      'readings',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getReadingByDate(String date) async {
    final db = await instance.database;
    final maps = await db.query(
      'readings',
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // --- PRAYER LOGS & INTENTIONS METHODS ---

  Future<int> logPrayerCompletion({
    required String prayerType,
    required String prayerName,
  }) async {
    final db = await instance.database;
    return await db.insert('prayer_logs', {
      'prayer_type': prayerType,
      'prayer_name': prayerName,
      'completed_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> getTotalPrayersCount() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM prayer_logs',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> calculateStreak() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT DISTINCT DATE(completed_at) as date 
      FROM prayer_logs 
      ORDER BY date DESC
    ''');

    if (maps.isEmpty) return 0;

    int streak = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime expectedDate = today;

    final firstLoggedDate = DateTime.parse(maps.first['date'] as String);
    if (firstLoggedDate.isBefore(today)) {
      expectedDate = today.subtract(const Duration(days: 1));
      if (firstLoggedDate.isBefore(expectedDate)) return 0;
    }

    for (var map in maps) {
      final logDate = DateTime.parse(map['date'] as String);
      if (logDate.year == expectedDate.year &&
          logDate.month == expectedDate.month &&
          logDate.day == expectedDate.day) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<List<Map<String, dynamic>>> getFilteredPrayerHistory(
      String filter,
      ) async {
    final db = await instance.database;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (filter == 'today') {
      whereClause = 'completed_at >= ?';
      whereArgs = [todayStart.toIso8601String()];
    } else if (filter == 'yesterday') {
      final startOfYesterday = todayStart.subtract(const Duration(days: 1));
      whereClause = 'completed_at >= ? AND completed_at < ?';
      whereArgs = [
        startOfYesterday.toIso8601String(),
        todayStart.toIso8601String(),
      ];
    } else if (filter == 'last_week') {
      final lastWeek = now.subtract(const Duration(days: 7)).toIso8601String();
      whereClause = 'completed_at >= ?';
      whereArgs = [lastWeek];
    } else if (filter == 'last_month') {
      final lastMonth =
      now.subtract(const Duration(days: 30)).toIso8601String();
      whereClause = 'completed_at >= ?';
      whereArgs = [lastMonth];
    }

    return await db.query(
      'prayer_logs',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'completed_at DESC',
    );
  }

  /// Exact-match version of "what's done today", used by the Dashboard.
  /// Replaces the old pattern of fetching every log row for today and
  /// running `.contains('mercy')`-style substring checks in Dart — this
  /// resolves each row to a [PrayerType] via [PrayerType.fromDbValue]
  /// (exact match first, substring only as a fallback for rows logged
  /// before this enum existed) and returns the set of types completed
  /// today in a single query.
  Future<Set<PrayerType>> getTodaysCompletedTypes() async {
    final rows = await getFilteredPrayerHistory('today');
    final completed = <PrayerType>{};
    for (final row in rows) {
      final type = PrayerType.fromDbValue(row['prayer_type'] as String?) ??
          PrayerType.fromDbValue(row['prayer_name'] as String?);
      if (type != null) completed.add(type);
    }
    return completed;
  }

  Future<int> resetTodaysPrayers() async {
    final db = await instance.database;
    final now = DateTime.now();
    final startOfDay =
    DateTime(now.year, now.month, now.day).toIso8601String();
    return await db.delete(
      'prayer_logs',
      where: 'completed_at >= ?',
      whereArgs: [startOfDay],
    );
  }

  Future<List<Map<String, dynamic>>> getIntentions({
    required String category,
  }) async {
    final db = await instance.database;
    return await db.query(
      'intentions',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> addIntention({
    required String category,
    required String intention,
  }) async {
    final db = await instance.database;
    return await db.insert('intentions', {
      'category': category,
      'intention': intention,
      'is_answered': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> toggleIntentionAnswered(int id, bool isAnswered) async {
    final db = await instance.database;
    return await db.update(
      'intentions',
      {'is_answered': isAnswered ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteIntention(int id) async {
    final db = await instance.database;
    return await db.delete('intentions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}