import 'package:flutter/material.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/core/constants.dart';
import 'package:operation_001/daily_reading_model.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/utils/liturgical_color.dart';
import 'package:operation_001/widgets/amharic_readings_coming_soon_note.dart';

class GospelOfTheDayCard extends StatelessWidget {
  const GospelOfTheDayCard({
    super.key,
    required this.readingFuture,
    required this.onOpen,
  });

  final Future<DailyReading?> readingFuture;
  final VoidCallback onOpen;

  static final RegExp _citationPattern = RegExp(r'\d+\s*[:\-–—‐‑]\s*\d+');
  static final RegExp _sourcePrefix = RegExp(
    r'^(?:a reading from(?: the holy gospel according to)?|the holy gospel according to)\s+',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ac = AppColors.of(context);
    final tint = liturgicalColorTints[liturgicalColorForDate(DateTime.now())]!
        .resolve(theme.brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListenableBuilder(
        listenable: LanguageController.instance,
        builder: (context, child) {
          final isAmharic = LanguageController.instance.isAmharic;
          final langCode = isAmharic ? 'am' : 'en';
          final l10n = AppLocalizations.of(context);
          final showAmharicNote = isAmharic && !amharicReadingsAvailable;

          return Material(
            color: colorScheme.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 4, child: ColoredBox(color: tint)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.gospelOfTheDay.toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: ac.goldReadable,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FutureBuilder<DailyReading?>(
                          future: readingFuture,
                          builder: (context, snapshot) {
                            final reading = snapshot.data;
                            final available =
                                reading != null &&
                                !_isUnavailable(reading, langCode);
                            if (!available) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (showAmharicNote) ...[
                                    const AmharicReadingsComingSoonNote(),
                                    const SizedBox(height: 10),
                                  ],
                                  _buildFallbackLink(
                                    l10n.openTodaysGospel,
                                    theme,
                                  ),
                                ],
                              );
                            }

                            final excerpt = _excerpt(reading, langCode);
                            if (excerpt.isEmpty) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (showAmharicNote) ...[
                                    const AmharicReadingsComingSoonNote(),
                                    const SizedBox(height: 10),
                                  ],
                                  _buildFallbackLink(
                                    l10n.openTodaysGospel,
                                    theme,
                                  ),
                                ],
                              );
                            }

                            final citation = _citation(reading, langCode);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  excerpt,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 16,
                                    fontStyle: FontStyle.italic,
                                    height: 1.5,
                                  ),
                                ),
                                if (citation.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    citation,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: ac.goldReadable,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                                if (showAmharicNote) ...[
                                  const SizedBox(height: 10),
                                  const AmharicReadingsComingSoonNote(),
                                ],
                                const SizedBox(height: 10),
                                _buildFallbackLink(l10n.readFullGospel, theme),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFallbackLink(String label, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.arrow_forward, size: 14, color: theme.colorScheme.primary),
      ],
    );
  }

  bool _isUnavailable(DailyReading reading, String langCode) {
    final text = reading.getGospelText(langCode).trim();
    return text.isEmpty ||
        text.toLowerCase().contains('please check back on this date');
  }

  String _citation(DailyReading reading, String langCode) {
    final text = reading.getGospelText(langCode).trim();
    final paragraphs = text.split(RegExp(r'\n\s*\n'));
    if (paragraphs.length > 1) {
      final first = _stripSourcePrefix(paragraphs.first);
      if (_citationPattern.hasMatch(first)) return first;
    }

    final title = reading.getGospelTitle(langCode).trim();
    if (_citationPattern.hasMatch(title)) return _stripSourcePrefix(title);

    final colon = title.indexOf(':');
    if (colon != -1 && colon < title.length - 1) {
      final candidate = title.substring(colon + 1).trim();
      if (_citationPattern.hasMatch(candidate)) return candidate;
    }
    return '';
  }

  String _excerpt(DailyReading reading, String langCode) {
    final text = reading.getGospelText(langCode).trim();
    final paragraphs = text.split(RegExp(r'\n\s*\n'));
    final body =
        paragraphs.length > 1 &&
            _citationPattern.hasMatch(_stripSourcePrefix(paragraphs.first))
        ? paragraphs.sublist(1).join('\n\n')
        : text;

    final cleaned = body
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .replaceAll(RegExp(r'^\s*\d{1,3}\s+', multiLine: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return '';

    final sentence = RegExp(r'^(.+?[.!?])(?:\s|$)').firstMatch(cleaned);
    var candidate = sentence?.group(1)?.trim() ?? cleaned;
    if (candidate.length <= 120) return candidate;

    var cut = candidate.substring(0, 120);
    final lastSpace = cut.lastIndexOf(' ');
    if (lastSpace > 60) cut = cut.substring(0, lastSpace);
    return '${cut.trimRight()}…';
  }

  String _stripSourcePrefix(String value) {
    return value.trim().replaceFirst(_sourcePrefix, '').trim();
  }
}
