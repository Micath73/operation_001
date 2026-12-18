import 'package:flutter/material.dart';

import '../controllers/bible_navigation_controller.dart';

/// Shared "Open verse" navigation used by notes and saved verses.
///
/// Requests the target passage from the Bible tab and closes the current
/// route (the notes library or a sheet) so the reader becomes visible.
class BibleNavigator {
  const BibleNavigator._();

  static void open(
    BuildContext context, {
    String? bookId,
    String? bookName,
    required int chapter,
    int? verseStart,
    int? verseEnd,
    String? translation,
  }) {
    BibleNavigationController.instance.request(
      BibleLocation(
        bookId: bookId,
        bookName: bookName,
        chapter: chapter,
        verseStart: verseStart,
        verseEnd: verseEnd,
        translation: translation,
      ),
    );
    final route = ModalRoute.of(context);
    if (route?.canPop ?? false) {
      Navigator.of(context).pop();
    }
  }
}
