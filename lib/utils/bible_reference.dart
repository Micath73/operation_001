/// A parsed reference such as `Genesis 1:2-3 (Douay-Rheims)`.
class BibleReference {
  final String bookName;
  final int chapter;
  final List<int> verses;
  final String? translation;

  const BibleReference({
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.translation,
  });

  int? get verseStart =>
      verses.isEmpty ? null : verses.reduce((a, b) => a < b ? a : b);

  int? get verseEnd =>
      verses.isEmpty ? null : verses.reduce((a, b) => a > b ? a : b);
}

final RegExp _referencePattern = RegExp(
  r'^(.+?)\s+(\d+):(\d+(?:\s*[-,–]\s*\d+)*)\s*(?:\(([^)]+)\))?\s*$',
);

/// Parses a human reference line, returning null when it is not one.
BibleReference? parseBibleReference(String raw) {
  final match = _referencePattern.firstMatch(raw.trim());
  if (match == null) return null;

  final bookName = (match.group(1) ?? '').trim();
  final chapter = int.tryParse(match.group(2) ?? '');
  final versesPart = match.group(3) ?? '';
  final translation = match.group(4)?.trim();
  if (bookName.isEmpty || chapter == null) return null;

  final verses = <int>[];
  for (final part in versesPart.split(',')) {
    final bounds = part
        .trim()
        .split(RegExp(r'[-–]'))
        .map((value) => int.tryParse(value.trim()))
        .whereType<int>()
        .toList();
    if (bounds.isEmpty) continue;
    if (bounds.length == 1) {
      verses.add(bounds.first);
    } else {
      final start = bounds.first;
      final end = bounds.last;
      if (start <= end) {
        for (var verse = start; verse <= end; verse++) {
          verses.add(verse);
        }
      } else {
        verses
          ..add(start)
          ..add(end);
      }
    }
  }

  return BibleReference(
    bookName: bookName,
    chapter: chapter,
    verses: verses,
    translation: translation,
  );
}

/// Cleans a stored verse bookmark for display.
///
/// Removes the trailing reference (which is already shown as the source line)
/// and drops verse numbers when only a single verse was saved.
String cleanSavedVerseText(String text, String reference) {
  final cleaned = <String>[];
  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line == reference.trim()) continue;
    // A trailing reference line left inside the saved text.
    if (cleaned.isNotEmpty && parseBibleReference(line) != null) continue;
    cleaned.add(line);
  }

  final numberedPattern = RegExp(r'^(\d+)\s+');
  final numberedCount = cleaned
      .where((line) => numberedPattern.hasMatch(line))
      .length;

  if (numberedCount <= 1) {
    return cleaned
        .map((line) => line.replaceFirst(numberedPattern, ''))
        .join('\n')
        .trim();
  }
  return cleaned
      .map(
        (line) => line.replaceFirstMapped(numberedPattern, (m) => '${m[1]}  '),
      )
      .join('\n')
      .trim();
}
