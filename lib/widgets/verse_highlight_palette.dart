import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// One named highlight color stored in `bible_highlights.color_key`.
class VerseHighlightColor {
  final String key;
  final Color base;
  final String Function(AppLocalizations l10n) label;

  const VerseHighlightColor({
    required this.key,
    required this.base,
    required this.label,
  });
}

/// The five manuscript-inspired highlight colors.
///
/// Only the stable [VerseHighlightColor.key] is persisted in the database, so
/// the tones can be tuned here without migrating stored rows.
class VerseHighlightPalette {
  VerseHighlightPalette._();

  static const gold = VerseHighlightColor(
    key: 'gold',
    base: Color(0xFFE0B84F),
    label: _goldLabel,
  );
  static const sage = VerseHighlightColor(
    key: 'sage',
    base: Color(0xFF8DB38B),
    label: _sageLabel,
  );
  static const sky = VerseHighlightColor(
    key: 'sky',
    base: Color(0xFF7FB0D6),
    label: _skyLabel,
  );
  static const rose = VerseHighlightColor(
    key: 'rose',
    base: Color(0xFFE39AAE),
    label: _roseLabel,
  );
  static const lavender = VerseHighlightColor(
    key: 'lavender',
    base: Color(0xFFB5A2D6),
    label: _lavenderLabel,
  );

  static const List<VerseHighlightColor> all = <VerseHighlightColor>[
    gold,
    sage,
    sky,
    rose,
    lavender,
  ];

  static VerseHighlightColor? byKey(String? key) {
    if (key == null) return null;
    for (final color in all) {
      if (color.key == key) return color;
    }
    return null;
  }

  /// Soft marker tint painted behind the verse text (never the verse number).
  ///
  /// The alpha stays low so `onSurface` body text keeps WCAG AA contrast in
  /// both light and dark themes.
  static Color tint(BuildContext context, String? colorKey) {
    final entry = byKey(colorKey);
    if (entry == null) return Colors.transparent;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return entry.base.withValues(alpha: isDark ? 0.30 : 0.35);
  }
}

String _goldLabel(AppLocalizations l10n) => l10n.bibleHighlightGold;
String _sageLabel(AppLocalizations l10n) => l10n.bibleHighlightSage;
String _skyLabel(AppLocalizations l10n) => l10n.bibleHighlightSky;
String _roseLabel(AppLocalizations l10n) => l10n.bibleHighlightRose;
String _lavenderLabel(AppLocalizations l10n) =>
    l10n.bibleHighlightLavender;
