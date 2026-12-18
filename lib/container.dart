import 'package:flutter/material.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/prayer_category_screen.dart';
import 'package:operation_001/theme_tokens.dart';

class Contain extends StatelessWidget {
  final String title;
  final List<NovenaCombo> prayers;

  const Contain({super.key, required this.title, required this.prayers});

  IconData _getCategoryIcon(String categoryTitle) {
    final lower = categoryTitle.toLowerCase();
    if (lower.contains('everyday')) return Icons.wb_sunny_rounded;
    if (lower.contains('anchors')) return Icons.anchor_rounded;
    if (lower.contains('protection') || lower.contains('warfare'))
      return Icons.shield_rounded;
    if (lower.contains('repentance') || lower.contains('mercy'))
      return Icons.favorite_rounded;
    if (lower.contains('eucharistic')) return Icons.church_rounded;
    if (lower.contains('marian')) return Icons.star_rounded;
    if (lower.contains('intercession')) return Icons.people_rounded;
    return Icons.self_improvement_rounded;
  }

  String _getLocalizedContainerTitle(String originalTitle, bool isAmharic) {
    if (!isAmharic) return originalTitle;

    final lower = originalTitle.toLowerCase();
    if (lower.contains('everyday essentials')) return 'የዕለት ተዕለት መሠረታዊ ጸሎቶች';
    if (lower.contains('anchors of the day')) return 'የዕለቱ ዋና ዋና ጸሎቶች';
    if (lower.contains('protection') || lower.contains('warfare'))
      return 'ጥበቃ እና መንፈሳዊ ውጊያ';
    if (lower.contains('repentance') || lower.contains('mercy'))
      return 'ንስሐ እና ምሕረት';
    if (lower.contains('eucharistic')) return 'የቅዱስ ቁርባን ጸሎቶች';
    if (lower.contains('marian')) return 'የእመቤታችን ጸሎቶች';
    if (lower.contains('intercession')) return 'ምልጃ እና ለሌሎች መጸለይ';
    if (lower.contains('reflection') || lower.contains('surrender'))
      return 'መንፈሳዊ ማሰላሰል እና እጅ መስጠት';
    return originalTitle;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, child) {
        final isAmharic = LanguageController.instance.isAmharic;
        final localizedTitle = _getLocalizedContainerTitle(title, isAmharic);
        final categoryIcon = _getCategoryIcon(title);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => PrayerCategoryScreen(
                    categoryTitle: localizedTitle,
                    prayers: prayers,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                Positioned(
                  right: -25,
                  top: -15,
                  bottom: -15,
                  child: Container(
                    width: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.primary.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        height: 74,
                        width: 74,
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: cs.primary.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            categoryIcon,
                            color: cs.primary,
                            size: 34,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isAmharic ? 'ምድብ' : 'CATEGORY',
                              style: tt.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                                letterSpacing: isAmharic ? 0 : 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              localizedTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    isAmharic
                                        ? '${prayers.length} ጸሎቶች'
                                        : 'Explore (${prayers.length})',
                                    style: tt.labelMedium?.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: cs.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                    color: cs.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
