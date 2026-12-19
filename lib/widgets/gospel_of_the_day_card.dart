import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/core/constants.dart';
import 'package:operation_001/daily_reading_model.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/theme/home_palette.dart';
import 'package:operation_001/utils/liturgical_color.dart';

class GospelOfTheDayCard extends StatefulWidget {
  const GospelOfTheDayCard({
    super.key,
    required this.readingFuture,
    required this.onOpen,
  });

  final Future<DailyReading?> readingFuture;
  final VoidCallback onOpen;

  @override
  State<GospelOfTheDayCard> createState() => _GospelOfTheDayCardState();
}

class _GospelOfTheDayCardState extends State<GospelOfTheDayCard> {
  bool _isPressed = false;

  static final RegExp _citationPattern = RegExp(r'\d+\s*[:\-–—‐‑]\s*\d+');
  static final RegExp _sourcePrefix = RegExp(
    r'^(?:a reading from(?: the holy gospel according to)?|the holy gospel according to)\s+',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surfaceColor = HomePalette.card(context);
    final borderColor = HomePalette.cardBorder(context);
    final shadow = HomePalette.cardShadow(context);

    final isDark = theme.brightness == Brightness.dark;
    final eyebrowColor = isDark
        ? const Color(0xFFC9A24A)
        : HomePalette.goldDark;
    final liturgicalDotColor =
        liturgicalColorTints[liturgicalColorForDate(DateTime.now())]!.resolve(
          theme.brightness,
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListenableBuilder(
        listenable: LanguageController.instance,
        builder: (context, child) {
          final isAmharic = LanguageController.instance.isAmharic;
          final langCode = isAmharic ? 'am' : 'en';
          final l10n = AppLocalizations.of(context);
          final showAmharicNote = isAmharic && !amharicReadingsAvailable;

          return Container(
            constraints: const BoxConstraints(minHeight: 76),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: [shadow],
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onOpen,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: FutureBuilder<DailyReading?>(
                  future: widget.readingFuture,
                  builder: (context, snapshot) {
                    final reading = snapshot.data;
                    final available =
                        reading != null && !_isUnavailable(reading, langCode);
                    final citation = available
                        ? _citation(reading, langCode)
                        : '';
                    final excerpt = available
                        ? _excerpt(reading, langCode)
                        : '';
                    final displayCitation = citation.isNotEmpty
                        ? citation
                        : (available
                              ? l10n.gospelOfTheDay
                              : l10n.openTodaysGospel);

                    final gospelIcon = SvgPicture.asset(
                      'assets/icons/bible_icon.svg',
                      width: 56,
                      height: 56,
                      placeholderBuilder: (context) => Icon(
                        Icons.menu_book_rounded,
                        size: 32,
                        color: HomePalette.gold,
                      ),
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.menu_book_rounded,
                        size: 32,
                        color: HomePalette.gold,
                      ),
                    );

                    final readButton = GestureDetector(
                      onTapDown: (_) => setState(() => _isPressed = true),
                      onTapUp: (_) {
                        setState(() => _isPressed = false);
                        widget.onOpen();
                      },
                      onTapCancel: () => setState(() => _isPressed = false),
                      child: AnimatedScale(
                        scale: _isPressed ? 0.97 : 1.0,
                        duration: const Duration(milliseconds: 120),
                        curve: Curves.easeOutCubic,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          height: 44,
                          constraints: const BoxConstraints(
                            minWidth: 88,
                            minHeight: 44,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFF2CB63), Color(0xFFC98F25)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border(
                              top: BorderSide(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 1.0,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFC98F25,
                                ).withValues(alpha: _isPressed ? 0.22 : 0.45),
                                blurRadius: _isPressed ? 7 : 14,
                                offset: Offset(0, _isPressed ? 3 : 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.readAction,
                                style: TextStyle(
                                  color: HomePalette.navy(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: HomePalette.navy(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 280;

                        final middleContent = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: liturgicalDotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.gospelOfTheDay.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: eyebrowColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayCitation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            if (excerpt.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                excerpt,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  color: HomePalette.textMuted(context),
                                ),
                              ),
                            ],
                            if (showAmharicNote) ...[
                              const SizedBox(height: 2),
                              Text(
                                'የአማርኛው መጽሐፍ ቅዱስ በቅርቡ ይካተታል።',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  color: HomePalette.textMuted(context),
                                ),
                              ),
                            ],
                          ],
                        );

                        if (isNarrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  gospelIcon,
                                  const SizedBox(width: 12),
                                  Expanded(child: middleContent),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: readButton,
                              ),
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            gospelIcon,
                            const SizedBox(width: 12),
                            Expanded(child: middleContent),
                            const SizedBox(width: 10),
                            readButton,
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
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
