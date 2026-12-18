class Quote {
  final String text;
  final String author;
  final String? textAm;
  final String? authorAm;

  Quote({
    required this.text,
    required this.author,
    this.textAm,
    this.authorAm,
  });

  factory Quote.fromMap(Map<String, dynamic> map) {
    return Quote(
      text: _stringValue(map['text']) ??
          _stringValue(map['quote']) ??
          _stringValue(map['content']) ??
          'Be not afraid, for I am with you always.',
      author: _stringValue(map['author']) ??
          _stringValue(map['verse']) ??
          _stringValue(map['reference']) ??
          'Isaiah 41:10',
      textAm: _stringValue(map['textAm']) ?? _stringValue(map['text_am']),
      authorAm: _stringValue(map['authorAm']) ?? _stringValue(map['author_am']),
    );
  }

  String getText(bool isAmharic) {
    if (isAmharic && _hasValue(textAm)) {
      return textAm!.trim();
    }
    return text;
  }

  String getAuthor(bool isAmharic) {
    if (isAmharic && _hasValue(authorAm)) {
      return authorAm!.trim();
    }
    return author;
  }

  static String? _stringValue(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}
