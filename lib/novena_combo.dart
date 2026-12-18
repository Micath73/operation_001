import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/prayer_data.dart';

/// Represents a single prayer/devotion entry.
class NovenaCombo {
  final String text;
  final String? titleAm;
  final String imagePath;
  final String category;
  final String? categoryAm;
  final String? webUrl;
  final bool isOnline;
  final List<String> tags;
  final String? jsonAsset; // Pointer to the local lesson JSON asset

  /// e.g. 'Protection & Spiritual Warfare', 'Marian Devotions',
  /// 'Repentance & Mercy'. Defaults to 'Anytime'.
  final List<String> intentions;

  /// Any of: 'morning', 'midday', 'evening', 'night', 'anytime'.
  /// Used only by [PrayerMoment.forTime] to pick a hero-banner
  /// suggestion — does not gate visibility elsewhere.
  final List<String> suggestedTimes;

  const NovenaCombo({
    required this.text,
    this.titleAm,
    required this.imagePath,
    required this.category,
    this.categoryAm,
    this.webUrl,
    this.isOnline = false,
    this.tags = const [],
    this.jsonAsset,
    this.intentions = const ['Anytime'],
    this.suggestedTimes = const ['anytime'],
  });
}

extension LocalizedNovenaCombo on NovenaCombo {
  String localizedText({
    required bool isAmharic,
    required AppLocalizations l10n,
  }) {
    if (isAmharic && titleAm != null && titleAm!.trim().isNotEmpty) {
      return titleAm!;
    }
    if (!isAmharic) return text;

    // 1. Check localizations first for special screens
    final lower = text.toLowerCase().trim();
    if (lower.contains('angelus')) {
      return l10n.angelus;
    }
    if (lower.contains('divine mercy chaplet') || lower.contains('chaplet')) {
      return l10n.divineMercyChaplet;
    }
    if (lower.contains('rosary')) {
      return l10n.rosary;
    }

    // 2. Query masterPrayerDB in PrayerData directly for titleAm
    final steps = PrayerData.getPrayer(text);
    if (steps.isNotEmpty && steps.first.titleAm.isNotEmpty) {
      return steps.first.titleAm;
    }

    // 3. Fallback to object property if present
    try {
      final dynamic mirror = this;
      if (mirror.amharicText != null &&
          mirror.amharicText.toString().isNotEmpty) {
        return mirror.amharicText.toString();
      }
    } catch (_) {}

    return text;
  }
}
