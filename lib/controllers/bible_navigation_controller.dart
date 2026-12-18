import 'package:flutter/foundation.dart';

/// A target location inside the Bible reader.
class BibleLocation {
  final String? bookId;
  final String? bookName;
  final int chapter;
  final int? verseStart;
  final int? verseEnd;
  final String? translation;
  final bool pulse;

  const BibleLocation({
    this.bookId,
    this.bookName,
    required this.chapter,
    this.verseStart,
    this.verseEnd,
    this.translation,
    this.pulse = true,
  });
}

/// Requests navigation to a Bible passage from anywhere in the app.
///
/// [Home] listens so the Bible bottom tab becomes selected, and the Bible
/// reader consumes the pending [BibleLocation] when it is next built.
class BibleNavigationController extends ChangeNotifier {
  BibleNavigationController._();

  static final BibleNavigationController instance =
      BibleNavigationController._();

  BibleLocation? _pending;

  BibleLocation? get pending => _pending;

  /// Returns the pending location once and clears it.
  BibleLocation? consume() {
    final value = _pending;
    _pending = null;
    return value;
  }

  void request(BibleLocation location) {
    _pending = location;
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    _pending = null;
  }
}
