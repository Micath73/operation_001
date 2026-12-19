import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:operation_001/quote.dart';

class QuoteService {
  static Future<List<Quote>> getAllQuotes() async {
    try {
      return await _loadQuotes();
    } catch (e, stack) {
      debugPrint("QuoteService JSON Error loading quotes: $e");
      debugPrint(stack.toString());
      return const <Quote>[];
    }
  }

  static Future<Quote> getTodayQuote() async {
    try {
      final quotes = await _loadQuotes();

      if (quotes.isEmpty) {
        return _fallbackQuote();
      }

      final now = DateTime.now();
      final startOfYear = DateTime(now.year, 1, 1);
      final dayOfYear = now.difference(startOfYear).inDays + 1;
      final index = dayOfYear % quotes.length;

      return quotes[index];
    } catch (e, stack) {
      debugPrint("QuoteService JSON Error on today's quote: $e");
      debugPrint(stack.toString());
      return _fallbackQuote();
    }
  }

  static Future<List<Quote>> _loadQuotes() async {
    final String response = await rootBundle.loadString(
      'assets/json/quotes.json',
    );
    final dynamic decoded = jsonDecode(response);

    if (decoded is! List) {
      return const <Quote>[];
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) => Quote.fromMap(item))
        .where((quote) => quote.text.isNotEmpty)
        .toList();
  }

  static Quote _fallbackQuote() {
    return Quote(
      text: 'Be not afraid, for I am with you always.',
      author: 'Isaiah 41:10',
      textAm: 'አትፍራ፤ እኔ ከአንተ ጋር ነኝና፤',
      authorAm: 'ኢሳይያስ 41:10',
    );
  }
}
