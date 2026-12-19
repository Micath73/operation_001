import 'dart:async';

import 'package:flutter/foundation.dart';

import '../db_helper.dart';
import '../models/lesson_note.dart';

/// In-memory view of the persisted lesson notes.
///
/// Notes are stored in the same sqflite database as the saved-quote bookmarks
/// so both libraries share one storage mechanism and identical durability
/// guarantees. The repository is a [ChangeNotifier] so the Notes page and the
/// lesson reader stay in sync after an add, edit, or delete.
class LessonNoteRepository extends ChangeNotifier {
  static final LessonNoteRepository instance = LessonNoteRepository();

  final List<LessonNote> _notes = <LessonNote>[];
  final StreamController<List<LessonNote>> _changes =
      StreamController<List<LessonNote>>.broadcast();
  bool _loaded = false;

  bool get isLoaded => _loaded;

  List<LessonNote> get notes => List<LessonNote>.unmodifiable(_notes);

  /// Emits the current notes immediately, then every subsequent change.
  Stream<List<LessonNote>> watchNotes() async* {
    yield notes;
    yield* _changes.stream;
  }

  Future<void> load({bool force = false}) async {
    if (_loaded && !force) return;
    final rows = await DatabaseHelper.instance.getLessonNotes();
    _notes
      ..clear()
      ..addAll(rows.map(LessonNote.fromMap));
    _sortNotes();
    _loaded = true;
    _notify();
  }

  /// Notes for one lesson, newest first.
  List<LessonNote> notesForLesson(String lessonId) {
    return _notes
        .where((note) => note.lessonId == lessonId)
        .toList(growable: false);
  }

  /// Notes whose saved Bible range overlaps [chapter]/[verse].
  List<LessonNote> notesForBibleReference({
    required String bookId,
    required int chapter,
    int? verse,
  }) {
    return _notes
        .where((note) {
          if (!note.isBible) return false;
          if (note.bibleBookId != bookId) return false;
          if (note.bibleChapter != chapter) return false;
          if (verse == null) return true;
          final start = note.verseStart;
          final end = note.verseEnd ?? start;
          if (start == null) return true;
          final upper = end ?? start;
          return start <= verse && upper >= verse;
        })
        .toList(growable: false);
  }

  /// The most recent whole-lesson note for [lessonId], if one exists.
  LessonNote? wholeLessonNote(String lessonId) {
    for (final note in _notes) {
      if (note.lessonId == lessonId && note.isWholeLesson) return note;
    }
    return null;
  }

  LessonNote? noteById(int id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  /// All paragraph notes on [blockIndex], newest first.
  List<LessonNote> notesForBlock(String lessonId, int blockIndex) {
    return _notes
        .where(
          (note) => note.lessonId == lessonId && note.blockIndex == blockIndex,
        )
        .toList(growable: false);
  }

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
    final now = DateTime.now();
    final note = LessonNote(
      lessonId: lessonId,
      lessonTitle: lessonTitle,
      lessonTitleAm: lessonTitleAm,
      blockIndex: blockIndex,
      quotedText: _clip(quotedText),
      body: body.trim(),
      title: _clean(title),
      sourceType: sourceType,
      bibleBookId: _clean(bibleBookId),
      bibleBookName: _clean(bibleBookName),
      bibleChapter: bibleChapter,
      verseStart: verseStart,
      verseEnd: verseEnd ?? verseStart,
      bibleTranslation: _clean(bibleTranslation),
      referenceLabel: _clean(referenceLabel),
      createdAt: now,
      updatedAt: now,
    );
    final id = await DatabaseHelper.instance.insertLessonNote(note.toMap());
    final saved = note.copyWith(id: id);
    _notes.add(saved);
    _sortNotes();
    _notify();
    return saved;
  }

  /// Updates the body and, when provided, the optional title.
  Future<LessonNote?> updateNoteContent(
    LessonNote note, {
    String? title,
    String? body,
  }) async {
    if (note.id == null) return null;
    final nextTitle = _clean(title);
    final updated = note.copyWith(
      title: nextTitle,
      clearTitle: nextTitle == null,
      body: (body ?? note.body).trim(),
      updatedAt: DateTime.now(),
    );
    await DatabaseHelper.instance.updateLessonNote(note.id!, updated.toMap());
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      _notes[index] = updated;
    } else {
      _notes.add(updated);
    }
    _sortNotes();
    _notify();
    return updated;
  }

  Future<LessonNote?> updateNoteBody(LessonNote note, String body) {
    return updateNoteContent(note, body: body);
  }

  /// Deletes [id] and returns the removed note so callers can offer Undo.
  Future<LessonNote?> deleteNote(int id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    final removed = index >= 0 ? _notes[index] : null;
    await DatabaseHelper.instance.deleteLessonNote(id);
    if (index >= 0) {
      _notes.removeAt(index);
      _notify();
    }
    return removed;
  }

  /// Re-inserts a previously deleted note (used by the Undo snackbar).
  Future<void> restoreNote(LessonNote note) async {
    final restored = note.id == null
        ? await addNote(
            lessonId: note.lessonId,
            lessonTitle: note.lessonTitle,
            lessonTitleAm: note.lessonTitleAm,
            blockIndex: note.blockIndex,
            quotedText: note.quotedText,
            body: note.body,
            title: note.title,
            sourceType: note.sourceType,
            bibleBookId: note.bibleBookId,
            bibleBookName: note.bibleBookName,
            bibleChapter: note.bibleChapter,
            verseStart: note.verseStart,
            verseEnd: note.verseEnd,
            bibleTranslation: note.bibleTranslation,
            referenceLabel: note.referenceLabel,
          )
        : note;
    if (note.id != null) {
      await DatabaseHelper.instance.insertLessonNote(restored.toMap());
      _notes.add(restored);
      _sortNotes();
      _notify();
    }
  }

  /// Seeds in-memory data for widget tests without touching the database.
  @visibleForTesting
  void debugSeed(Iterable<LessonNote> seed) {
    _notes
      ..clear()
      ..addAll(seed);
    _sortNotes();
    _loaded = true;
    _notify();
  }

  void _notify() {
    notifyListeners();
    if (!_changes.isClosed) {
      _changes.add(notes);
    }
  }

  void _sortNotes() {
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  String? _clip(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.length <= 160 ? trimmed : trimmed.substring(0, 160);
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
