import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/novena_section.dart';
import 'package:operation_001/prayer_categories.dart';
import 'package:operation_001/screens/lesson_detail_screen.dart';

/// Resolves complete [NovenaCombo] metadata (artwork, bilingual titles,
/// category, tags) and opens [LessonDetailScreen] consistently from any entry
/// point (home carousel, See All grid, Notes, or catechetical sheets).
class LessonNavigator {
  LessonNavigator._();

  static const List<NovenaCombo> _extraKnownLessons = [
    NovenaCombo(
      text: 'The Sacrament of the Holy Eucharist',
      titleAm: 'ቅዱስ ቁርባን (ምሥጢረ ቁርባን)',
      imagePath: 'assets/Devotions & Sacraments/Adoration.jpg',
      category: 'Devotions',
      categoryAm: 'ዕለታዊ ጸሎቶች',
      tags: ['Eucharist', 'Adoration', 'Sacrament'],
      jsonAsset: 'assets/json/lessons/sacrament_of_the_eucharist.json',
    ),
    NovenaCombo(
      text: 'St. Augustine of Hippo',
      titleAm: 'አውግስጢኖስ',
      imagePath: 'assets/saints/st_augustine.jpg',
      category: 'Doctors of the Church',
      tags: ['Doctor', 'Grace', 'Theology', 'Augustine'],
      jsonAsset: 'assets/saints/08_august.json',
    ),
    NovenaCombo(
      text: 'St. Ambrose of Milan',
      imagePath: 'assets/saints/placeholder.jpg',
      category: 'Doctors of the Church',
      tags: ['Doctor', 'Liturgy', 'Preaching', 'Ambrose'],
      jsonAsset: 'assets/saints/12_december.json',
    ),
    NovenaCombo(
      text: 'St. Jerome',
      titleAm: 'ቅዱስ ጀሮም',
      imagePath: 'assets/saints/st_jerome.jpg',
      category: 'Doctors of the Church',
      tags: ['Doctor', 'Scripture', 'Vulgate', 'Jerome'],
      jsonAsset: 'assets/saints/09_september.json',
    ),
    NovenaCombo(
      text: 'St. Gregory the Great',
      imagePath: 'assets/saints/placeholder.jpg',
      category: 'Doctors of the Church',
      tags: ['Doctor', 'Pope', 'Liturgy', 'Gregory'],
      jsonAsset: 'assets/saints/09_september.json',
    ),
    NovenaCombo(
      text: 'Divine Motherhood of Mary (Theotokos)',
      titleAm: 'የማርያም እመ አምላክነት (ቴዎቶኮስ)',
      imagePath: 'assets/Dogma/Theotokos.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Theotokos', 'Marian Dogma'],
      jsonAsset: 'assets/json/lessons/divine_motherhood_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Perpetual Virginity of Mary',
      titleAm: 'የማርያም ዘላለማዊ ድንግልና',
      imagePath: 'assets/Dogma/Perpetual Virginity of Mary.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Virginity', 'Marian Dogma'],
      jsonAsset: 'assets/json/lessons/perpetual_virginity_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Immaculate Conception of Mary',
      titleAm: 'የማርያም ንጽሕት ጽንሰት',
      imagePath: 'assets/Dogma/The Immaculate Conception of Mary.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Immaculate Conception', 'Grace'],
      jsonAsset: 'assets/json/lessons/immaculate_conception_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Assumption of Mary into Heaven',
      titleAm: 'የማርያም ወደ ሰማይ ዕርገት',
      imagePath: 'assets/Dogma/The Assumption of Mary into Heaven.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Assumption', 'Heaven'],
      jsonAsset: 'assets/json/lessons/assumption_of_mary.json',
    ),
  ];

  static List<NovenaCombo> get allKnownLessons => <NovenaCombo>[
    ...NovenaSection.spiritualLessons,
    ...NovenaSection.novenaTitles,
    ...PrayerLibrary.all,
    ..._extraKnownLessons,
  ];

  static String _idFromPath(String? path) {
    if (path == null) return '';
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';
    return p.basenameWithoutExtension(trimmed).toLowerCase();
  }

  static String _pick(String? preferred, String? fallback) {
    if (preferred != null && preferred.trim().isNotEmpty) {
      return preferred.trim();
    }
    return fallback?.trim() ?? '';
  }

  static String? _pickNullable(String? preferred, String? fallback) {
    if (preferred != null && preferred.trim().isNotEmpty) {
      return preferred.trim();
    }
    if (fallback != null && fallback.trim().isNotEmpty) {
      return fallback.trim();
    }
    return null;
  }

  static NovenaCombo _mergeCombo(
    NovenaCombo input,
    NovenaCombo candidate, {
    String? fallbackTitle,
    String? fallbackTitleAm,
  }) {
    return NovenaCombo(
      text: _pick(input.text, _pick(candidate.text, fallbackTitle)),
      titleAm: _pickNullable(
        input.titleAm,
        _pickNullable(candidate.titleAm, fallbackTitleAm),
      ),
      imagePath: _pick(input.imagePath, candidate.imagePath),
      category: _pick(input.category, candidate.category),
      categoryAm: _pickNullable(input.categoryAm, candidate.categoryAm),
      webUrl: _pickNullable(input.webUrl, candidate.webUrl),
      isOnline: input.isOnline || candidate.isOnline,
      tags: input.tags.isNotEmpty ? input.tags : candidate.tags,
      jsonAsset: _pickNullable(input.jsonAsset, candidate.jsonAsset),
      intentions: input.intentions,
      suggestedTimes: input.suggestedTimes,
    );
  }

  static String _humanizeLessonId(String query) {
    final raw = p.basenameWithoutExtension(query.trim());
    if (raw.isEmpty) return '';
    final words = raw
        .split(RegExp(r'[_\s-]+'))
        .where((word) => word.isNotEmpty);
    return words
        .map(
          (word) => word.length == 1
              ? word.toUpperCase()
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  static bool canOpen(String lessonId) {
    final query = lessonId.trim();
    if (query.isEmpty) return false;
    if (query.toLowerCase().endsWith('.json')) return true;
    final resolved = resolveLesson(query);
    final asset = resolved.jsonAsset?.trim() ?? '';
    return asset.isNotEmpty &&
        allKnownLessons.any(
          (item) =>
              (item.jsonAsset?.trim().toLowerCase() ?? '') ==
              asset.toLowerCase(),
        );
  }

  static NovenaCombo resolveLesson(
    dynamic input, {
    String? fallbackTitle,
    String? fallbackTitleAm,
  }) {
    final known = allKnownLessons;

    if (input is NovenaCombo) {
      final targetAsset = input.jsonAsset?.trim() ?? '';
      final targetAssetLower = targetAsset.toLowerCase();
      final targetId = _idFromPath(targetAsset);
      final targetTitleLower = input.text.trim().toLowerCase();

      if (targetAsset.isNotEmpty && targetTitleLower.isNotEmpty) {
        for (final candidate in known) {
          final candidateAsset = candidate.jsonAsset?.trim() ?? '';
          if (candidateAsset.toLowerCase() == targetAssetLower &&
              candidate.text.trim().toLowerCase() == targetTitleLower) {
            return _mergeCombo(
              input,
              candidate,
              fallbackTitle: fallbackTitle,
              fallbackTitleAm: fallbackTitleAm,
            );
          }
        }
      }

      if (targetAsset.isNotEmpty) {
        for (final candidate in known) {
          final candidateAsset = candidate.jsonAsset?.trim() ?? '';
          if (candidateAsset.isEmpty) continue;
          final candidateAssetLower = candidateAsset.toLowerCase();
          final candidateId = _idFromPath(candidateAsset);
          if (candidateAssetLower == targetAssetLower ||
              (targetId.isNotEmpty && candidateId == targetId)) {
            return _mergeCombo(
              input,
              candidate,
              fallbackTitle: fallbackTitle,
              fallbackTitleAm: fallbackTitleAm,
            );
          }
        }
      }

      if (targetTitleLower.isNotEmpty) {
        for (final candidate in known) {
          final candidateTitle = candidate.text.trim().toLowerCase();
          final candidateTitleAm =
              candidate.titleAm?.trim().toLowerCase() ?? '';
          if (candidateTitle == targetTitleLower ||
              (candidateTitleAm.isNotEmpty &&
                  candidateTitleAm == targetTitleLower)) {
            return _mergeCombo(
              input,
              candidate,
              fallbackTitle: fallbackTitle,
              fallbackTitleAm: fallbackTitleAm,
            );
          }
        }
      }

      return NovenaCombo(
        text: _pick(input.text, fallbackTitle),
        titleAm: _pickNullable(input.titleAm, fallbackTitleAm),
        imagePath: input.imagePath,
        category: input.category,
        categoryAm: input.categoryAm,
        webUrl: input.webUrl,
        isOnline: input.isOnline,
        tags: input.tags,
        jsonAsset: input.jsonAsset,
        intentions: input.intentions,
        suggestedTimes: input.suggestedTimes,
      );
    }

    if (input is String) {
      final query = input.trim();
      final queryLower = query.toLowerCase();
      final queryBase = query.isEmpty ? '' : p.basename(queryLower);
      final queryId = _idFromPath(query);

      if (query.isNotEmpty) {
        for (final candidate in known) {
          final candidateAsset = candidate.jsonAsset?.trim() ?? '';
          if (candidateAsset.isEmpty) continue;
          final candidateLower = candidateAsset.toLowerCase();
          final candidateBase = p.basename(candidateLower);
          final candidateId = _idFromPath(candidateAsset);
          if (candidateLower == queryLower ||
              candidateBase == queryBase ||
              (queryId.isNotEmpty && candidateId == queryId)) {
            return candidate;
          }
        }

        for (final candidate in known) {
          final candidateTitle = candidate.text.trim().toLowerCase();
          final candidateTitleAm =
              candidate.titleAm?.trim().toLowerCase() ?? '';
          if (candidateTitle == queryLower ||
              (candidateTitleAm.isNotEmpty && candidateTitleAm == queryLower)) {
            return candidate;
          }
        }
      }

      final String? resolvedAsset;
      if (query.isEmpty) {
        resolvedAsset = null;
      } else if (query.contains('/') || queryLower.endsWith('.json')) {
        resolvedAsset = query;
      } else {
        resolvedAsset = 'assets/json/lessons/$query.json';
      }

      final resolvedTitle = _pick(fallbackTitle, _humanizeLessonId(query));
      return NovenaCombo(
        text: resolvedTitle,
        titleAm: _pickNullable(fallbackTitleAm, null),
        imagePath: '',
        category: '',
        jsonAsset: resolvedAsset,
      );
    }

    throw ArgumentError('Invalid lesson input type: ${input.runtimeType}');
  }

  static Future<void> open(
    BuildContext context,
    dynamic lessonInput, {
    int? blockIndex,
    String? fallbackTitle,
    String? fallbackTitleAm,
  }) async {
    final combo = resolveLesson(
      lessonInput,
      fallbackTitle: fallbackTitle,
      fallbackTitleAm: fallbackTitleAm,
    );
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonDetailScreen(
          lessonItem: combo,
          initialBlockIndex: blockIndex,
        ),
      ),
    );
  }
}
