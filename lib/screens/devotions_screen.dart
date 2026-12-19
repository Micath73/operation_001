import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/screens/stations_of_the_cross_screen.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/screens/patron_saint_lifehacks_screen.dart';

class DevotionsScreen extends StatelessWidget {
  const DevotionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, _) {
        final isAmharic = LanguageController.instance.isAmharic;
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: AppColors.of(context).background,
          appBar: AppBar(
            backgroundColor: cs.surface,
            foregroundColor: cs.onSurface,
            surfaceTintColor: Colors.transparent,
            title: Text(
              isAmharic ? 'መንፈሳዊ ተግባራት' : 'Devotions & Utilities',
              style: GoogleFonts.notoSerif(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 20.0,
            ),
            children: [
              // Header description
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 20.0,
                  left: 4.0,
                  right: 4.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAmharic
                          ? 'የእለት ተዕለት መንፈሳዊ ጉዞ'
                          : 'Daily Spiritual Companions',
                      style: GoogleFonts.notoSerif(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isAmharic
                          ? 'የተመረጡ በይነ-መረብ አልባ የካቶሊክ ጸሎቶች እና መንፈሳዊ መመሪያዎች'
                          : 'Interactive, offline-first Catholic devotions and spiritual guides.',
                      style: GoogleFonts.notoSans(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              // 1. Stations of the Cross (Interactive Devotion)
              _buildFeaturedCard(
                context: context,
                cs: cs,
                isDark: isDark,
                tag: isAmharic ? 'ፍኖተ መስቀል' : 'Interactive Devotion',
                title: isAmharic
                    ? 'የመስቀል መንገድ ጸሎት (ፍኖተ መስቀል)'
                    : 'Stations of the Cross (Via Crucis)',
                subtitle: isAmharic
                    ? 'ከመክፈቻ ጸሎት እስከ 14ቱ ማረፊያዎች እና መደምደሚያ ቡራኬ ከነምንባባቱ'
                    : 'Complete 14 stations with Opening & Concluding Rites, scripture options, and traditional hymns.',
                icon: Icons.church_rounded,
                accentColor: cs.primary,
                actionLabel: isAmharic ? 'ጸሎቱን ጀምር' : 'Begin Prayer',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const StationsOfTheCrossScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              // 2. Patron Saint Lifehacks (Interactive Directory)
              _buildFeaturedCard(
                context: context,
                cs: cs,
                isDark: isDark,
                tag: isAmharic ? 'የቅዱሳን መመሪያ' : 'Saint Directory',
                title: isAmharic
                    ? 'የጠባቂ ቅዱሳን መመሪያ (Patron Saint Lifehacks)'
                    : 'Patron Saint Lifehacks & Guides',
                subtitle: isAmharic
                    ? 'በተለያዩ የሕይወት ፈተናዎች፣ ሥራ፣ ጥናትና ጤና ወቅት አማላጅነታቸው የሚጠየቁ ቅዱሳን ተግባራዊ መመሪያ'
                    : 'Searchable directory of Patron Saints categorized by real-life situations, career, study, and daily intentions.',
                icon: Icons.auto_awesome_rounded,
                accentColor: cs.secondary,
                actionLabel: isAmharic ? 'ቅዱሳንን ፈልግ' : 'Explore Saints',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PatronSaintLifehacksScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeaturedCard({
    required BuildContext context,
    required ColorScheme cs,
    required bool isDark,
    required String tag,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: accentColor, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tag,
                              style: GoogleFonts.notoSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            style: GoogleFonts.notoSerif(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  subtitle,
                  style: GoogleFonts.notoSans(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      actionLabel,
                      style: GoogleFonts.notoSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: accentColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
