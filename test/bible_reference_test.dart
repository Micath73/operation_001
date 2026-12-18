import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/utils/bible_reference.dart';

void main() {
  test('parses reference labels', () {
    final ref = parseBibleReference('Genesis 1:2-3 (Douay-Rheims)')!;
    expect(ref.bookName, 'Genesis');
    expect(ref.chapter, 1);
    expect(ref.verses, [2, 3]);
    expect(ref.verseStart, 2);
    expect(ref.verseEnd, 3);
    expect(ref.translation, 'Douay-Rheims');

    final numberedBook = parseBibleReference('1 Samuel 3:4')!;
    expect(numberedBook.bookName, '1 Samuel');
    expect(numberedBook.chapter, 3);
    expect(numberedBook.verses, [4]);

    final mixed = parseBibleReference('Psalm 23:1, 3-4')!;
    expect(mixed.verses, [1, 3, 4]);

    expect(parseBibleReference('Saint Augustine'), isNull);
    expect(parseBibleReference('Anonymous'), isNull);
  });

  test('single saved verse loses its number and duplicate reference', () {
    const reference = 'Genesis 1:6 (Douay-Rheims)';
    const legacy =
        '6  And God said: Let there be a firmament.\n\nGenesis 1:6 (Douay-Rheims)';
    expect(
      cleanSavedVerseText(legacy, reference),
      'And God said: Let there be a firmament.',
    );
  });

  test('multiple saved verses keep numbers and drop the reference', () {
    const reference = 'Genesis 1:1-2 (Douay-Rheims)';
    const legacy =
        '1  In the beginning God created.\n2  And the earth was void.\n\n$reference';
    expect(
      cleanSavedVerseText(legacy, reference),
      '1  In the beginning God created.\n2  And the earth was void.',
    );
  });
}
