import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/language_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson_block.dart';
import '../theme.dart';
import '../theme_tokens.dart';
import 'app_toast.dart';
import 'reference_bottom_sheet.dart';

/// Single renderer for lesson content blocks, matching the article view in
/// `lesson_detail_screen.dart` so authored lessons look identical everywhere.
class LessonBlockWidget extends StatelessWidget {
  final LessonBlock block;
  final bool selected;
  final bool pulse;
  final int noteCount;
  final String? noteTooltip;
  final VoidCallback? onTap;
  final VoidCallback? onNoteTap;

  const LessonBlockWidget({
    super.key,
    required this.block,
    this.selected = false,
    this.pulse = false,
    this.noteCount = 0,
    this.noteTooltip,
    this.onTap,
    this.onNoteTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, _) {
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final isAmharic = LanguageController.instance.isAmharic;
        final ac = AppColors.of(context);

        final body = switch (block) {
          HeadingBlock(:final text, :final textAm) => Padding(
            padding: const EdgeInsets.only(top: 22.0, bottom: 10.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 3.5,
                  height: 22,
                  margin: const EdgeInsets.only(top: 3, right: 10),
                  decoration: BoxDecoration(
                    color: ac.goldDecorative,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: Text(
                    localized(text, textAm),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                      height: 1.32,
                      fontFamilyFallback: isAmharic
                          ? const [
                              'Noto Sans Ethiopic',
                              'Abyssinica SIL',
                              'Kefa',
                            ]
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ParagraphBlock(:final text, :final textAm) => Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: Text(
              localized(text, textAm),
              style: isAmharic
                  ? AppTheme.amharicBody(context, fontSize: 17)
                  : theme.textTheme.bodyLarge?.copyWith(
                      height: 1.68,
                      color: cs.onSurface,
                    ),
            ),
          ),
          ScriptureBlock(
            :final reference,
            :final referenceAm,
            :final text,
            :final textAm,
          ) =>
            Container(
              margin: const EdgeInsets.symmetric(vertical: 14.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(
                      alpha: isDark ? 0.45 : 0.55,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: cs.primary.withValues(alpha: 0.16),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 4, color: ac.goldDecorative),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.format_quote_rounded,
                                      size: 18,
                                      color: cs.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        localized(reference, referenceAm),
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: cs.primary,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(
                                        Icons.copy_rounded,
                                        size: 17,
                                        color: cs.onSurfaceVariant,
                                      ),
                                      tooltip: isAmharic
                                          ? 'ጥቅሱን ቅዳ'
                                          : 'Copy Scripture',
                                      onPressed: () {
                                        final refStr = localized(
                                          reference,
                                          referenceAm,
                                        );
                                        final txtStr = localized(text, textAm);
                                        Clipboard.setData(
                                          ClipboardData(
                                            text: '"$txtStr" — $refStr',
                                          ),
                                        );
                                        AppToast.success(
                                          context,
                                          AppLocalizations.of(
                                            context,
                                          ).toastCopied,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '"${localized(text, textAm)}"',
                                  style: isAmharic
                                      ? AppTheme.amharicBody(
                                          context,
                                          fontSize: 16,
                                        )
                                      : theme.textTheme.bodyMedium?.copyWith(
                                          fontStyle: FontStyle.italic,
                                          color: cs.onSurface,
                                          height: 1.58,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          PrayerBlock(
            :final title,
            :final titleAm,
            :final text,
            :final textAm,
          ) =>
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16.0),
              padding: const EdgeInsets.all(18.0),
              decoration: BoxDecoration(
                color: ac.secondaryContainer.withValues(
                  alpha: isDark ? 0.55 : 0.60,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ac.goldDecorative.withValues(alpha: 0.30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ac.goldDecorative.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: ac.goldReadable,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    localized(title, titleAm),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                    softWrap: true,
                  ),
                  Container(
                    width: 44,
                    height: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: ac.goldDecorative.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    localized(text, textAm),
                    textAlign: TextAlign.center,
                    style: isAmharic
                        ? AppTheme.amharicBody(context, fontSize: 16)
                        : theme.textTheme.bodyMedium?.copyWith(
                            height: 1.62,
                            fontStyle: FontStyle.italic,
                            color: cs.onSurface,
                          ),
                  ),
                ],
              ),
            ),
          CalloutBlock(
            :final title,
            :final titleAm,
            :final text,
            :final textAm,
          ) =>
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: Material(
                  color: cs.surfaceContainerLow,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    side: BorderSide(color: cs.outline),
                  ),
                  child: InkWell(
                    onTap: () {
                      ReferenceBottomSheet.show(
                        context,
                        localized(title, titleAm).isNotEmpty
                            ? localized(title, titleAm)
                            : 'Reference',
                        localized(text, textAm),
                      );
                    },
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: 4, color: ac.goldDecorative),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: ac.info.withValues(alpha: 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      size: 18,
                                      color: ac.info,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (title != null &&
                                            title.isNotEmpty) ...[
                                          Text(
                                            localized(title, titleAm),
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: cs.onSurface,
                                                ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                        ],
                                        Text(
                                          localized(text, textAm),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: cs.onSurfaceVariant,
                                                height: 1.45,
                                              ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        };

        final decorated = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              left: -8,
              right: -8,
              top: -2,
              bottom: -2,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: selected
                      ? ac.goldDecorative.withValues(
                          alpha: isDark ? 0.14 : 0.10,
                        )
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onTap,
              child: body,
            ),
            if (noteCount > 0 && onNoteTap != null)
              Positioned(
                top: -4,
                right: 2,
                child: _BlockNoteBadge(
                  count: noteCount,
                  tooltip: noteTooltip,
                  onTap: onNoteTap!,
                  color: ac.goldDecorative,
                  background: cs.surface,
                  foreground: ac.goldReadable,
                ),
              ),
          ],
        );

        if (!pulse) return decorated;

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            final glow = 1 - (2 * value - 1).abs();
            return Container(
              decoration: BoxDecoration(
                color: ac.goldDecorative.withValues(
                  alpha: 0.05 + (isDark ? 0.24 : 0.16) * glow,
                ),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: ac.goldDecorative.withValues(
                    alpha: 0.12 + 0.45 * glow,
                  ),
                ),
              ),
              child: child,
            );
          },
          child: decorated,
        );
      },
    );
  }
}

class _BlockNoteBadge extends StatelessWidget {
  const _BlockNoteBadge({
    required this.count,
    required this.tooltip,
    required this.onTap,
    required this.color,
    required this.background,
    required this.foreground,
  });

  final int count;
  final String? tooltip;
  final VoidCallback onTap;
  final Color color;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final badge = Material(
      key: const ValueKey('block-note-badge'),
      color: background,
      elevation: 1,
      shape: CircleBorder(
        side: BorderSide(color: color.withValues(alpha: 0.55)),
      ),
      child: InkResponse(
        onTap: onTap,
        radius: 18,
        containedInkWell: true,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 24,
          height: 24,
          child: Center(
            child: Badge.count(
              count: count,
              isLabelVisible: count > 1,
              backgroundColor: color,
              textColor: background,
              textStyle: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              child: Icon(
                Icons.sticky_note_2_rounded,
                size: 13,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) return badge;
    return Tooltip(message: tooltip!, child: badge);
  }
}
