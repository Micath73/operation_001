import '../controllers/language_controller.dart';

/// Values stored in [LessonNote.sourceType].
class NoteSource {
  NoteSource._();

  static const String lesson = 'lesson';
  static const String bible = 'bible';
}

/// Bible passage metadata carried from the reader into the note editor.
class BibleNoteContext {
  final String bookId;
  final String bookName;
  final int chapter;
  final int verseStart;
  final int verseEnd;
  final String translation;
  final String referenceLabel;

  const BibleNoteContext({
    required this.bookId,
    required this.bookName,
    required this.chapter,
    required this.verseStart,
    required this.verseEnd,
    required this.translation,
    required this.referenceLabel,
  });
}

/// A personal reflection attached to a spiritual lesson or a Bible passage.
///
/// A [blockIndex] of `null` means the note is a whole-lesson note. When a
/// note is about a specific paragraph, [blockIndex] points at that block and
/// [quotedText] holds a short excerpt for context in the notes list.
///
/// Notes saved before the v8 database carry only lesson fields; their
/// [sourceType] reads back as [NoteSource.lesson] and [title] is `null`, so
/// they keep rendering exactly as before.
class LessonNote {
  final int? id;
  final String lessonId;
  final String lessonTitle;
  final String? lessonTitleAm;
  final int? blockIndex;
  final String? quotedText;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Optional user-authored headline. When empty the first line of [body] is
  /// used as the headline instead.
  final String? title;

  /// [NoteSource.lesson] or [NoteSource.bible].
  final String sourceType;

  final String? bibleBookId;
  final String? bibleBookName;
  final int? bibleChapter;
  final int? verseStart;
  final int? verseEnd;
  final String? bibleTranslation;

  /// Human readable reference such as `Genesis 1:1-3 (NABRE)`.
  final String? referenceLabel;

  const LessonNote({
    this.id,
    required this.lessonId,
    required this.lessonTitle,
    this.lessonTitleAm,
    this.blockIndex,
    this.quotedText,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.sourceType = NoteSource.lesson,
    this.bibleBookId,
    this.bibleBookName,
    this.bibleChapter,
    this.verseStart,
    this.verseEnd,
    this.bibleTranslation,
    this.referenceLabel,
  });

  bool get isWholeLesson => blockIndex == null;

  bool get isBible => sourceType == NoteSource.bible;

  bool get hasTitle {
    final value = title?.trim();
    return value != null && value.isNotEmpty;
  }

  /// The card headline: the explicit title when present, otherwise the first
  /// line of the body so untitled notes still lead with something meaningful.
  String get headline {
    final value = title?.trim();
    if (value != null && value.isNotEmpty) return value;
    final lines = _bodyLines;
    return lines.isEmpty ? '' : lines.first;
  }

  /// The body shown under [headline]. When a title exists this is the whole
  /// body; otherwise the first line (already used as the headline) is removed.
  String get bodyBelowHeadline {
    if (hasTitle) return body.trim();
    final lines = _bodyLines;
    if (lines.length <= 1) return '';
    return lines.skip(1).join('\n').trim();
  }

  List<String> get _bodyLines {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return const [];
    return trimmed
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
  }

  /// Reference shown on Bible note cards, falling back to composed fields for
  /// notes saved before [referenceLabel] existed.
  String get referenceDisplay {
    final label = referenceLabel?.trim();
    if (label != null && label.isNotEmpty) return label;

    final book =
        (bibleBookName?.trim().isNotEmpty ?? false)
        ? bibleBookName!.trim()
        : (bibleBookId?.trim() ?? '');
    if (book.isEmpty) return '';

    final chapter = bibleChapter;
    if (chapter == null) return book;

    final start = verseStart;
    final end = verseEnd;
    final buffer = StringBuffer('$book $chapter');
    if (start != null) {
      buffer.write(':$start');
      if (end != null && end != start) buffer.write('-$end');
    }
    final translation = bibleTranslation?.trim();
    if (translation != null && translation.isNotEmpty) {
      buffer.write(' ($translation)');
    }
    return buffer.toString();
  }

  factory LessonNote.fromMap(Map<String, dynamic> map) {
    final rawSource = (map['source_type'] as String?)?.trim();
    return LessonNote(
      id: map['id'] as int?,
      lessonId: map['lesson_id'] as String? ?? '',
      lessonTitle: map['lesson_title'] as String? ?? '',
      lessonTitleAm: _clean(map['lesson_title_am']),
      blockIndex: map['block_index'] as int?,
      quotedText: _clean(map['quoted_text']),
      body: map['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      title: _clean(map['title']),
      sourceType: (rawSource == null || rawSource.isEmpty)
          ? NoteSource.lesson
          : rawSource,
      bibleBookId: _clean(map['bible_book_id']),
      bibleBookName: _clean(map['bible_book_name']),
      bibleChapter: _asInt(map['bible_chapter']),
      verseStart: _asInt(map['verse_start']),
      verseEnd: _asInt(map['verse_end']),
      bibleTranslation: _clean(map['bible_translation']),
      referenceLabel: _clean(map['reference_label']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'lesson_title_am': lessonTitleAm,
      'block_index': blockIndex,
      'quoted_text': quotedText,
      'body': body,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'title': title,
      'source_type': sourceType,
      'bible_book_id': bibleBookId,
      'bible_book_name': bibleBookName,
      'bible_chapter': bibleChapter,
      'verse_start': verseStart,
      'verse_end': verseEnd,
      'bible_translation': bibleTranslation,
      'reference_label': referenceLabel,
    };
  }

  LessonNote copyWith({
    int? id,
    String? lessonId,
    String? lessonTitle,
    String? lessonTitleAm,
    int? blockIndex,
    bool clearBlockIndex = false,
    String? quotedText,
    bool clearQuotedText = false,
    String? body,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? title,
    bool clearTitle = false,
    String? sourceType,
    String? bibleBookId,
    String? bibleBookName,
    int? bibleChapter,
    int? verseStart,
    int? verseEnd,
    String? bibleTranslation,
    String? referenceLabel,
  }) {
    return LessonNote(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      lessonTitleAm: lessonTitleAm ?? this.lessonTitleAm,
      blockIndex: clearBlockIndex ? null : (blockIndex ?? this.blockIndex),
      quotedText: clearQuotedText ? null : (quotedText ?? this.quotedText),
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: clearTitle ? null : (title ?? this.title),
      sourceType: sourceType ?? this.sourceType,
      bibleBookId: bibleBookId ?? this.bibleBookId,
      bibleBookName: bibleBookName ?? this.bibleBookName,
      bibleChapter: bibleChapter ?? this.bibleChapter,
      verseStart: verseStart ?? this.verseStart,
      verseEnd: verseEnd ?? this.verseEnd,
      bibleTranslation: bibleTranslation ?? this.bibleTranslation,
      referenceLabel: referenceLabel ?? this.referenceLabel,
    );
  }

  String titleFor(bool isAmharic) {
    if (isAmharic &&
        lessonTitleAm != null &&
        lessonTitleAm!.trim().isNotEmpty) {
      return lessonTitleAm!;
    }
    return lessonTitle;
  }

  /// Convenience for widgets that follow the active global language.
  String get localizedTitle => titleFor(LanguageController.instance.isAmharic);

  static String? _clean(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
