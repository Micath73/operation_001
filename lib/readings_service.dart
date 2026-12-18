import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:operation_001/daily_reading_model.dart';
import 'package:operation_001/readings_database_helper.dart';

class ReadingsService {
  final ReadingsDatabaseHelper _dbHelper = ReadingsDatabaseHelper.instance;
  final http.Client _httpClient;

  ReadingsService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  /// Main entry point: checks SQLite first, falls back to Universalis JSONP API.
  Future<DailyReading?> getReadingForDate(DateTime date) async {
    final dateKey = _formatDateKey(date);

    // 1. Check local SQLite cache
    final cachedData = await _dbHelper.getReadingByDate(dateKey);
    if (cachedData != null) {
      if (kDebugMode) {
        debugPrint(
          "⚡ [CACHE HIT] Loaded reading from local SQLite for $dateKey",
        );
      }
      return cachedData;
    }

    // 2. Fetch live data from API
    if (kDebugMode) {
      debugPrint(
        "🌐 [CACHE MISS] Fetching live readings from API for $dateKey...",
      );
    }

    try {
      final liveReading = await _fetchFromApi(date, dateKey);

      if (liveReading != null) {
        try {
          await _dbHelper.insertReading(liveReading);
          if (kDebugMode) {
            debugPrint("💾 [DATABASE] Cached reading for $dateKey locally.");
          }
        } catch (cacheError) {
          // A cache write failure must never discard successfully parsed data.
          if (kDebugMode) {
            debugPrint(
              "⚠️ [CACHE WRITE FAILED] Returning live reading for $dateKey: $cacheError",
            );
          }
        }
        return liveReading;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("⚠️ Network or parse error for $dateKey: $e");
      }
    }

    // 3. Fallback for dates beyond publication window
    return _buildFallbackReading(dateKey);
  }

  /// Concurrently prefetches a range of days and batch inserts them into SQLite.
  Future<void> prefetchReadingRange(DateTime startDate, int daysCount) async {
    final List<DailyReading> fetchedReadings = [];

    // Process in smaller batches of 3 to avoid flooding connection pool
    const int batchSize = 3;
    for (int i = 0; i < daysCount; i += batchSize) {
      final currentBatchCount = (i + batchSize > daysCount)
          ? daysCount - i
          : batchSize;

      final tasks = List.generate(currentBatchCount, (index) async {
        final targetDate = startDate.add(Duration(days: i + index));
        final dateKey = _formatDateKey(targetDate);

        final existing = await _dbHelper.getReadingByDate(dateKey);
        if (existing != null) return null;

        try {
          return await _fetchFromApi(targetDate, dateKey);
        } catch (_) {
          return null;
        }
      });

      final results = await Future.wait(tasks);
      fetchedReadings.addAll(results.whereType<DailyReading>());
    }

    if (fetchedReadings.isNotEmpty) {
      try {
        await _dbHelper.insertBatchReadings(fetchedReadings);
        if (kDebugMode) {
          debugPrint(
            "📦 [PREFETCH] Successfully batch-cached ${fetchedReadings.length} readings.",
          );
        }
      } catch (cacheError) {
        if (kDebugMode) {
          debugPrint("⚠️ [PREFETCH] Cache write failed: $cacheError");
        }
      }
    }
  }

  Future<DailyReading?> _fetchFromApi(DateTime date, String dateKey) async {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    final url = Uri.parse(
      "https://universalis.com/$year$month$day/jsonpmass.js",
    );

    final response = await _httpClient
        .get(url)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      if (kDebugMode) {
        debugPrint(
          "ℹ️ Universalis returned HTTP ${response.statusCode} for $dateKey",
        );
      }
      return null;
    }

    final rawBody = response.body.trim();

    // Guard against HTML error pages returned with 200 status
    if (rawBody.startsWith('<!DOCTYPE') || rawBody.startsWith('<html')) {
      if (kDebugMode) {
        debugPrint("ℹ️ Readings not yet available on API for date: $dateKey");
      }
      return null;
    }

    final Map<String, dynamic> json;
    try {
      json = _UniversalisJsParser(rawBody).parseRoot();
    } on FormatException catch (e) {
      if (kDebugMode) {
        debugPrint(
          "⚠️ Could not parse Universalis payload for $dateKey: ${e.message}",
        );
      }
      return null;
    }

    final liturgicalTitle = _sanitize(
      _safeString(json['day']) ?? "Daily Mass Readings",
    );
    final liturgicalColor = _extractColor(json['copyright']);

    final r1 = json['Mass_R1'];
    final firstReadingTitle = r1 is Map
        ? _sanitize(_safeString(r1['heading']) ?? "First Reading")
        : "First Reading";
    final firstReadingText = r1 is Map
        ? _sanitize(
            "${_safeString(r1['source']) ?? ''}\n\n${_safeString(r1['text']) ?? ''}",
          )
        : '';

    final ps = json['Mass_Ps'];
    final psalmResponse = ps is Map
        ? _sanitize(_safeString(ps['heading']) ?? "Responsorial Psalm")
        : "Responsorial Psalm";
    final psalmText = ps is Map
        ? _sanitize(
            "${_safeString(ps['source']) ?? ''}\n\n${_safeString(ps['text']) ?? ''}",
          )
        : '';

    String? secondReadingTitle;
    String? secondReadingText;
    final r2 = json['Mass_R2'];
    if (r2 is Map) {
      secondReadingTitle = _sanitize(
        _safeString(r2['heading']) ?? "Second Reading",
      );
      secondReadingText = _sanitize(
        "${_safeString(r2['source']) ?? ''}\n\n${_safeString(r2['text']) ?? ''}",
      );
    }

    String? gospelAcclamation;
    final ga = json['Mass_GA'];
    if (ga is Map) {
      final text = _safeString(ga['text']) ?? '';
      if (text.isNotEmpty) {
        gospelAcclamation = _sanitize(text);
      }
    }

    final g = json['Mass_G'];
    final gospelTitle = g is Map
        ? _sanitize(_safeString(g['heading']) ?? "Gospel")
        : "Gospel";
    final gospelText = g is Map
        ? _sanitize(
            "${_safeString(g['source']) ?? ''}\n\n${_safeString(g['text']) ?? ''}",
          )
        : '';

    return DailyReading(
      id: dateKey,
      date: dateKey,
      liturgicalTitle: liturgicalTitle,
      liturgicalColor: liturgicalColor,
      firstReadingTitle: firstReadingTitle,
      firstReadingText: firstReadingText,
      psalmResponse: psalmResponse,
      psalmText: psalmText,
      secondReadingTitle: secondReadingTitle,
      secondReadingText: secondReadingText,
      gospelAcclamation: gospelAcclamation,
      gospelTitle: gospelTitle,
      gospelText: gospelText,
    );
  }

  /// Placeholder for unpublished future dates
  DailyReading _buildFallbackReading(String dateKey) {
    return DailyReading(
      id: dateKey,
      date: dateKey,
      liturgicalTitle: "Mass Readings",
      liturgicalColor: "green",
      firstReadingTitle: "Readings Unavailable",
      firstReadingText:
          "Official liturgical readings for this date have not been published by the server yet. Please check back closer to this day.",
      psalmResponse: "Responsorial Psalm",
      psalmText: "The Lord is my shepherd; there is nothing I shall want.",
      gospelTitle: "Gospel",
      gospelText: "Please check back on this date for full Gospel text.",
    );
  }

  String? _safeString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    return value.toString();
  }

  String _sanitize(String raw) {
    if (raw.isEmpty) return raw;

    String text = raw;

    text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    text = text.replaceAll(
      RegExp(r'</(?:div|p)\s*>', caseSensitive: false),
      '\n',
    );
    text = text.replaceAll(RegExp(r'<[^>]*>'), '');

    text = text.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);?'), (match) {
      final code = int.parse(match.group(1)!, radix: 16);
      return String.fromCharCode(code);
    });

    text = text.replaceAllMapped(RegExp(r'&#([0-9]+);?'), (match) {
      final code = int.parse(match.group(1)!);
      return String.fromCharCode(code);
    });

    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#8217;', "'");

    text = text.replaceAllMapped(RegExp(r'([;:\.,!?])([A-Za-z])'), (match) {
      return '${match.group(1)} ${match.group(2)}';
    });

    return text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
  }

  String _extractColor(dynamic copyright) {
    final String raw;
    if (copyright is Map) {
      raw =
          _safeString(copyright['text']) ??
          _safeString(copyright['value']) ??
          '';
    } else {
      raw = _safeString(copyright) ?? '';
    }

    final lower = raw.toLowerCase();
    if (lower.contains('purple') || lower.contains('violet')) return 'purple';
    if (lower.contains('red')) return 'red';
    if (lower.contains('white') || lower.contains('gold')) return 'white';
    return 'green';
  }

  String _formatDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}

/// Minimal parser for the JavaScript payload served by Universalis.
///
/// Universalis returns a JSONP object whose string values may contain
/// JavaScript expressions such as:
///
///     "text".split("C").join(" you").split(4).join(" will ")
///
/// That is valid JavaScript but invalid JSON, so a plain `jsonDecode` throws.
/// This parser understands the small JS subset used by the endpoint
/// (objects, arrays, strings, numbers, booleans, null and split/join chains)
/// and returns a plain Dart map with all strings fully expanded.
class _UniversalisJsParser {
  _UniversalisJsParser(this._source);

  final String _source;
  int _pos = 0;

  Map<String, dynamic> parseRoot() {
    final brace = _source.indexOf('{');
    if (brace == -1) {
      throw const FormatException('No object literal found in response');
    }
    _pos = brace;

    final value = _parseValue();
    if (value is! Map<String, dynamic>) {
      throw const FormatException(
        'Root of Universalis payload is not an object',
      );
    }
    return value;
  }

  dynamic _parseValue() {
    _skipWhitespace();
    if (_pos >= _source.length) {
      throw const FormatException('Unexpected end of payload');
    }

    final char = _source[_pos];
    if (char == '{') return _parseObject();
    if (char == '[') return _parseArray();
    if (char == '"' || char == "'") return _parseStringExpression();
    if (char == 't' || char == 'f' || char == 'n') return _parseKeyword();
    if (char == '-' || _isDigit(char)) return _parseNumber();

    throw FormatException('Unexpected character "$char" at $_pos');
  }

  Map<String, dynamic> _parseObject() {
    _expect('{');
    final result = <String, dynamic>{};
    _skipWhitespace();

    if (_peek('}')) {
      _pos++;
      return result;
    }

    while (true) {
      _skipWhitespace();
      final key = _parseStringLiteral();
      _skipWhitespace();
      _expect(':');
      result[key] = _parseValue();
      _skipWhitespace();

      if (_peek(',')) {
        _pos++;
        continue;
      }
      _expect('}');
      break;
    }
    return result;
  }

  List<dynamic> _parseArray() {
    _expect('[');
    final result = <dynamic>[];
    _skipWhitespace();

    if (_peek(']')) {
      _pos++;
      return result;
    }

    while (true) {
      result.add(_parseValue());
      _skipWhitespace();

      if (_peek(',')) {
        _pos++;
        continue;
      }
      _expect(']');
      break;
    }
    return result;
  }

  String _parseStringExpression() {
    dynamic current = _parseStringLiteral();

    while (true) {
      _skipWhitespace();
      if (!_peek('.')) break;

      _pos++; // consume '.'
      final method = _parseIdentifier();
      _skipWhitespace();
      _expect('(');
      final argument = _parseStringArgument();
      _skipWhitespace();
      _expect(')');

      if (method == 'split') {
        if (current is! String) {
          throw FormatException('split() applied to a non-string at $_pos');
        }
        current = current.split(argument);
      } else if (method == 'join') {
        if (current is! List) {
          throw FormatException('join() applied to a non-array at $_pos');
        }
        current = current.join(argument);
      } else {
        throw FormatException('Unsupported string method "$method" at $_pos');
      }
    }

    if (current is! String) {
      throw const FormatException('String expression did not resolve to text');
    }
    return current;
  }

  String _parseStringArgument() {
    _skipWhitespace();
    if (_pos >= _source.length) {
      throw const FormatException('Missing method argument');
    }

    final char = _source[_pos];
    if (char == '"' || char == "'") {
      return _parseStringLiteral();
    }
    if (char == '-' || _isDigit(char)) {
      return _jsStringify(_parseNumber());
    }
    if (char == 't' || char == 'f' || char == 'n') {
      final value = _parseKeyword();
      if (value == null) return 'null';
      return value.toString();
    }

    throw FormatException('Unsupported method argument at $_pos');
  }

  String _parseStringLiteral() {
    _skipWhitespace();
    if (_pos >= _source.length) {
      throw const FormatException('Unexpected end of payload');
    }

    final quote = _source[_pos];
    if (quote != '"' && quote != "'") {
      throw FormatException('Expected string literal at $_pos');
    }
    _pos++;

    final buffer = StringBuffer();
    while (_pos < _source.length) {
      final char = _source[_pos++];
      if (char == quote) return buffer.toString();

      if (char != '\\') {
        buffer.write(char);
        continue;
      }

      if (_pos >= _source.length) break;
      final escape = _source[_pos++];
      if (escape == 'n') {
        buffer.write('\n');
      } else if (escape == 'r') {
        buffer.write('\r');
      } else if (escape == 't') {
        buffer.write('\t');
      } else if (escape == 'b') {
        buffer.write('\b');
      } else if (escape == 'f') {
        buffer.write('\f');
      } else if (escape == '\\') {
        buffer.write('\\');
      } else if (escape == '/') {
        buffer.write('/');
      } else if (escape == '"') {
        buffer.write('"');
      } else if (escape == "'") {
        buffer.write("'");
      } else if (escape == 'u') {
        if (_pos + 4 <= _source.length) {
          final hex = _source.substring(_pos, _pos + 4);
          buffer.writeCharCode(int.parse(hex, radix: 16));
          _pos += 4;
        }
      } else {
        buffer.write(escape);
      }
    }

    throw const FormatException('Unterminated string literal');
  }

  dynamic _parseKeyword() {
    if (_source.startsWith('true', _pos)) {
      _pos += 4;
      return true;
    }
    if (_source.startsWith('false', _pos)) {
      _pos += 5;
      return false;
    }
    if (_source.startsWith('null', _pos)) {
      _pos += 4;
      return null;
    }
    throw FormatException('Unexpected token at $_pos');
  }

  num _parseNumber() {
    final start = _pos;
    if (_peek('-')) _pos++;

    while (_pos < _source.length && _isDigit(_source[_pos])) {
      _pos++;
    }

    var isDouble = false;
    if (_pos < _source.length && _source[_pos] == '.') {
      isDouble = true;
      _pos++;
      while (_pos < _source.length && _isDigit(_source[_pos])) {
        _pos++;
      }
    }

    if (_pos < _source.length &&
        (_source[_pos] == 'e' || _source[_pos] == 'E')) {
      isDouble = true;
      _pos++;
      if (_pos < _source.length &&
          (_source[_pos] == '+' || _source[_pos] == '-')) {
        _pos++;
      }
      while (_pos < _source.length && _isDigit(_source[_pos])) {
        _pos++;
      }
    }

    final text = _source.substring(start, _pos);
    if (text.isEmpty || text == '-') {
      throw FormatException('Invalid number at $start');
    }
    return isDouble ? double.parse(text) : int.parse(text);
  }

  String _parseIdentifier() {
    final start = _pos;
    while (_pos < _source.length) {
      final code = _source.codeUnitAt(_pos);
      final isLetter =
          (code >= 0x41 && code <= 0x5A) ||
          (code >= 0x61 && code <= 0x7A) ||
          code == 0x5F ||
          code == 0x24;
      if (!isLetter) break;
      _pos++;
    }

    if (start == _pos) {
      throw FormatException('Expected method name at $_pos');
    }
    return _source.substring(start, _pos);
  }

  String _jsStringify(num value) {
    if (value is int || value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  void _skipWhitespace() {
    while (_pos < _source.length) {
      final code = _source.codeUnitAt(_pos);
      if (code == 0x20 || code == 0x09 || code == 0x0A || code == 0x0D) {
        _pos++;
      } else {
        break;
      }
    }
  }

  bool _peek(String char) => _pos < _source.length && _source[_pos] == char;

  void _expect(String char) {
    if (!_peek(char)) {
      throw FormatException('Expected "$char" at $_pos');
    }
    _pos++;
  }

  bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 0x30 && code <= 0x39;
  }
}
