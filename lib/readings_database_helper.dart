import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:operation_001/daily_reading_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ReadingsDatabaseHelper {
  static final ReadingsDatabaseHelper instance = ReadingsDatabaseHelper._init();
  static Database? _database;

  ReadingsDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('readings_cache.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgradeDB,
      onOpen: _ensureAmColumns,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE daily_readings (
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
        gospelText TEXT NOT NULL,
        liturgicalTitleAm TEXT,
        firstReadingTitleAm TEXT,
        firstReadingTextAm TEXT,
        psalmResponseAm TEXT,
        psalmTextAm TEXT,
        secondReadingTitleAm TEXT,
        secondReadingTextAm TEXT,
        gospelAcclamationAm TEXT,
        gospelTitleAm TEXT,
        gospelTextAm TEXT
      )
    ''');

    // Index on date column for sub-millisecond lookup performance
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_daily_readings_date ON daily_readings(date)',
    );

    await _ensureAmColumns(db);
    await _seedInitialData(db);
  }

  Future<void> _onUpgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Create index for existing databases migrating from v1
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_daily_readings_date ON daily_readings(date)',
      );
    }
    // Always self-heal the schema, even if the database was already at the
    // previous version but created before the *Am columns existed.
    await _ensureAmColumns(db);
    if (oldVersion < 3) {
      // Re-run the seed for databases created before the seed asset was
      // bundled. _seedInitialData is a no-op if rows already exist.
      await _seedInitialData(db);
    }
  }

  /// Columns added after the original schema was shipped. All are nullable so
  /// they can be appended to existing tables without rebuilding them.
  static const Map<String, String> _amColumns = {
    'liturgicalTitleAm': 'TEXT',
    'firstReadingTitleAm': 'TEXT',
    'firstReadingTextAm': 'TEXT',
    'psalmResponseAm': 'TEXT',
    'psalmTextAm': 'TEXT',
    'secondReadingTitleAm': 'TEXT',
    'secondReadingTextAm': 'TEXT',
    'gospelAcclamationAm': 'TEXT',
    'gospelTitleAm': 'TEXT',
    'gospelTextAm': 'TEXT',
  };

  /// Adds any missing *Am columns using `ALTER TABLE ... ADD COLUMN`.
  /// Safe to call on every open; it is a no-op once the schema is current.
  Future<void> _ensureAmColumns(Database db) async {
    try {
      final columns = await db.rawQuery('PRAGMA table_info(daily_readings)');
      final existing = columns
          .map((row) => row['name']?.toString())
          .whereType<String>()
          .toSet();

      for (final entry in _amColumns.entries) {
        if (existing.contains(entry.key)) continue;
        await db.execute(
          'ALTER TABLE daily_readings ADD COLUMN ${entry.key} ${entry.value}',
        );
        if (kDebugMode) {
          debugPrint("🛠️ [SCHEMA] Added missing column ${entry.key}");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("⚠️ [SCHEMA] Could not verify daily_readings columns: $e");
      }
    }
  }

  Future<void> _seedInitialData(Database db) async {
    try {
      // Avoid re-inserting a seed that has already been applied.
      final existingCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM daily_readings'),
      );
      if ((existingCount ?? 0) > 0) {
        if (kDebugMode) {
          debugPrint(
            "ℹ️ [SEED] Readings already cached ($existingCount rows). Skipping seed.",
          );
        }
        return;
      }

      final String jsonString;
      try {
        jsonString = await rootBundle.loadString(
          'assets/json/default_readings.json',
        );
      } on FlutterError catch (e) {
        if (kDebugMode) {
          debugPrint(
            "⚠️ [SEED SKIPPED] default_readings.json is not bundled: $e",
          );
        }
        return;
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);

      final batch = db.batch();
      for (final item in jsonList) {
        if (item is Map<String, dynamic>) {
          final reading = DailyReading.fromMap(item);
          batch.insert(
            'daily_readings',
            reading.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      await batch.commit(noResult: true);
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          "⚠️ [SEED FAILED] Could not pre-load initial JSON readings: $e",
        );
      }
    }
  }

  /// Inserts or updates a single reading in SQLite.
  Future<void> insertReading(DailyReading reading) async {
    final db = await database;
    await db.insert(
      'daily_readings',
      reading.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch inserts multiple readings in a single atomic transaction.
  Future<void> insertBatchReadings(List<DailyReading> readings) async {
    if (readings.isEmpty) return;
    final db = await database;
    final batch = db.batch();

    for (final reading in readings) {
      batch.insert(
        'daily_readings',
        reading.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Fetches reading by ISO date string (YYYY-MM-DD).
  Future<DailyReading?> getReadingByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'daily_readings',
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return DailyReading.fromMap(maps.first);
    }
    return null;
  }

  /// Clears database cache and optionally re-seeds default readings from assets.
  Future<void> clearReadingsCache({bool reseedDefaultData = true}) async {
    final db = await database;
    await db.delete('daily_readings');
    if (reseedDefaultData) {
      await _seedInitialData(db);
    }
  }

  /// Closes database connection safely on app shutdown.
  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
