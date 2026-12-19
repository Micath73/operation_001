import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/data/patron_saints_data.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/patron_saint.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/app_toast.dart';

class PatronSaintLifehacksScreen extends StatefulWidget {
  const PatronSaintLifehacksScreen({super.key});

  @override
  State<PatronSaintLifehacksScreen> createState() =>
      _PatronSaintLifehacksScreenState();
}

class _PatronSaintLifehacksScreenState
    extends State<PatronSaintLifehacksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PatronSaint> _filterSaints() {
    return patronSaintsList.where((saint) {
      final selectedId = _selectedCategoryId;
      if (selectedId != null && !saint.categoryIds.contains(selectedId)) {
        return false;
      }

      final query = _searchQuery;
      if (query.isEmpty) return true;

      bool matches(Iterable<String> values) =>
          values.any((value) => value.toLowerCase().contains(query));

      return saint.nameEn.toLowerCase().contains(query) ||
          saint.nameAm.toLowerCase().contains(query) ||
          saint.primaryCategoryEn.toLowerCase().contains(query) ||
          saint.primaryCategoryAm.toLowerCase().contains(query) ||
          saint.lifehackEn.toLowerCase().contains(query) ||
          saint.lifehackAm.toLowerCase().contains(query) ||
          saint.invocationEn.toLowerCase().contains(query) ||
          saint.invocationAm.toLowerCase().contains(query) ||
          saint.recognitionStatusEn.toLowerCase().contains(query) ||
          saint.recognitionStatusAm.toLowerCase().contains(query) ||
          (saint.recognitionNoteEn?.toLowerCase().contains(query) ?? false) ||
          (saint.recognitionNoteAm?.toLowerCase().contains(query) ?? false) ||
          (saint.fullPrayerEn?.toLowerCase().contains(query) ?? false) ||
          (saint.fullPrayerAm?.toLowerCase().contains(query) ?? false) ||
          matches(saint.categoriesEn) ||
          matches(saint.categoriesAm) ||
          matches(saint.situationTagsEn) ||
          matches(saint.situationTagsAm);
    }).toList();
  }

  Map<String, int> _categoryCounts() {
    final counts = <String, int>{};
    for (final saint in patronSaintsList) {
      for (final id in saint.categoryIds) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, _) {
        final isAmharic = LanguageController.instance.isAmharic;
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        final categoryCounts = _categoryCounts();
        final filteredSaints = _filterSaints();

        return Scaffold(
          backgroundColor: AppColors.of(context).background,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: cs.surface,
            foregroundColor: cs.onSurface,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              isAmharic ? 'የጠባቂ ቅዱሳን መመሪያ' : 'Patron Saint Lifehacks',
              style: GoogleFonts.notoSerif(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              // Search field & Category filters container
              Container(
                color: cs.surface,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    _buildSearchBar(cs, isAmharic),
                    const SizedBox(height: 12),
                    _buildCategoryChips(categoryCounts, cs, isAmharic),
                  ],
                ),
              ),

              const Divider(height: 1, thickness: 1),

              // Saints list
              Expanded(
                child: filteredSaints.isEmpty
                    ? _buildEmptyState(cs, isAmharic)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        itemCount:
                            filteredSaints.length + 1, // +1 for note banner
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _buildRespectfulNote(cs, isAmharic);
                          }
                          final saint = filteredSaints[index - 1];
                          return SaintCardWidget(
                            key: ValueKey(saint.id),
                            saint: saint,
                            cs: cs,
                            isDark: isDark,
                            isAmharic: isAmharic,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(ColorScheme cs, bool isAmharic) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.notoSans(fontSize: 14, color: cs.onSurface),
        decoration: InputDecoration(
          hintText: isAmharic
              ? 'ቅዱስ፣ ፈተና፣ ጭንቀት፣ ቴክኖሎጂ ወይም ጉዳይ ፈልግ…'
              : 'Search saint, exam, anxiety, gaming, peace…',
          hintStyle: GoogleFonts.notoSans(
            fontSize: 13,
            color: cs.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(Icons.search_rounded, color: cs.primary, size: 22),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(
    Map<String, int> counts,
    ColorScheme cs,
    bool isAmharic,
  ) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryChip(
            label: isAmharic
                ? 'ሁሉ (${patronSaintsList.length})'
                : 'All (${patronSaintsList.length})',
            isSelected: _selectedCategoryId == null,
            cs: cs,
            onTap: () {
              setState(() {
                _selectedCategoryId = null;
              });
            },
          ),
          const SizedBox(width: 8),
          ...patronCategories.map((category) {
            final isSelected = _selectedCategoryId == category.id;
            final label = isAmharic ? category.nameAm : category.nameEn;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _CategoryChip(
                label: '$label (${counts[category.id] ?? 0})',
                isSelected: isSelected,
                cs: cs,
                onTap: () {
                  setState(() {
                    _selectedCategoryId = isSelected ? null : category.id;
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRespectfulNote(ColorScheme cs, bool isAmharic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isAmharic
                  ? 'እነዚህ የጠባቂ ቅዱሳን ምልጃዎች በቤተክርስቲያን የዘመናት ጸሎትና መንፈሳዊ ልምድ ላይ የተመሠረቱ ሲሆን፣ ሁልጊዜም ከተግባራዊ ጥረት፣ ከሕክምናና ከቅን ጸሎት ጋር አብረው ይሄዳሉ።'
                  : 'These patronages reflect longstanding devotional tradition alongside practical effort, medical care, and honest prayer.',
              style: GoogleFonts.notoSans(
                fontSize: 11.5,
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs, bool isAmharic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 54,
              color: cs.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              isAmharic ? 'ምንም ቅዱስ አልተገኘም' : 'No Patron Saints Found',
              style: GoogleFonts.notoSerif(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isAmharic
                  ? 'የተለየ ቃል በመፈለግ ወይም የምድብ ምርጫውን በማጽዳት በድጋሚ ይሞክሩ።'
                  : 'Try searching with a different keyword or resetting the category filter.',
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSans(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedCategoryId = null;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(isAmharic ? 'ሁሉንም አሳይ' : 'Reset Filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.primary,
                side: BorderSide(color: cs.primary.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SaintCardWidget extends StatefulWidget {
  final PatronSaint saint;
  final ColorScheme cs;
  final bool isDark;
  final bool isAmharic;

  const SaintCardWidget({
    super.key,
    required this.saint,
    required this.cs,
    required this.isDark,
    required this.isAmharic,
  });

  @override
  State<SaintCardWidget> createState() => _SaintCardWidgetState();
}

class _SaintCardWidgetState extends State<SaintCardWidget> {
  bool _isFullPrayerExpanded = false;

  @override
  Widget build(BuildContext context) {
    final saint = widget.saint;
    final cs = widget.cs;
    final isAmharic = widget.isAmharic;

    final name = isAmharic ? saint.nameAm : saint.nameEn;
    final primaryCategory = isAmharic
        ? saint.primaryCategoryAm
        : saint.primaryCategoryEn;
    final tags = isAmharic ? saint.situationTagsAm : saint.situationTagsEn;
    final lifehack = isAmharic ? saint.lifehackAm : saint.lifehackEn;
    final invocation = isAmharic ? saint.invocationAm : saint.invocationEn;
    final recognitionStatus = isAmharic
        ? saint.recognitionStatusAm
        : saint.recognitionStatusEn;
    final recognitionNote = isAmharic
        ? saint.recognitionNoteAm
        : saint.recognitionNoteEn;
    final fullPrayer = isAmharic ? saint.fullPrayerAm : saint.fullPrayerEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category pill & Recognition status & Feast Day
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Primary Category Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    primaryCategory,
                    style: GoogleFonts.notoSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                // Recognition status badge (if present)
                if (recognitionStatus.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      recognitionStatus,
                      style: GoogleFonts.notoSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: cs.secondary,
                      ),
                    ),
                  ),
                // Feast day badge (if present)
                if (saint.feastDay != null && saint.feastDay!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 11,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          saint.feastDay!,
                          style: GoogleFonts.notoSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            // Saint Name & Icon
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: GoogleFonts.notoSerif(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                      height: 1.25,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: cs.primary,
                  ),
                ),
              ],
            ),

            // Recognition note (canonization / tradition / patronage details)
            if (recognitionNote != null && recognitionNote.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 14,
                      color: cs.primary.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        recognitionNote,
                        style: GoogleFonts.notoSans(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Situation Tags
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.6),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    '#$tag',
                    style: GoogleFonts.notoSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 12),

            // Lifehack Context / Tradition
            Text(
              lifehack,
              style: GoogleFonts.notoSans(
                fontSize: 13,
                height: 1.5,
                color: cs.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 14),

            // Invocation Prayer Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.volunteer_activism_rounded,
                        size: 15,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isAmharic ? 'ጸሎትና ምልጃ' : 'Invocation Prayer',
                        style: GoogleFonts.notoSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 15,
                          color: cs.primary.withValues(alpha: 0.8),
                        ),
                        tooltip: isAmharic ? 'ጸሎቱን ቅዳ' : 'Copy prayer',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: invocation));
                          final l10n = AppLocalizations.of(context);
                          AppToast.success(context, l10n.prayerCopied);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    invocation,
                    style: GoogleFonts.notoSerif(
                      fontSize: 13.5,
                      fontStyle: FontStyle.italic,
                      height: 1.6,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            // Full Prayer Section (Optional expandable)
            if (fullPrayer != null && fullPrayer.isNotEmpty) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  setState(() {
                    _isFullPrayerExpanded = !_isFullPrayerExpanded;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isFullPrayerExpanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isAmharic
                            ? (_isFullPrayerExpanded
                                  ? 'ባህላዊ ሙሉ ጸሎት ደብቅ'
                                  : 'ባህላዊ ሙሉ ጸሎት አንብብ')
                            : (_isFullPrayerExpanded
                                  ? 'Hide Traditional Prayer'
                                  : 'Read Full Traditional Prayer'),
                        style: GoogleFonts.notoSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isFullPrayerExpanded) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isAmharic
                                ? 'ባህላዊ የተሟላ ጸሎት'
                                : 'Full Traditional Prayer',
                            style: GoogleFonts.notoSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 15,
                              color: cs.primary,
                            ),
                            tooltip: isAmharic ? 'ጸሎቱን ቅዳ' : 'Copy full prayer',
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: fullPrayer),
                              );
                              final l10n = AppLocalizations.of(context);
                              AppToast.success(context, l10n.fullPrayerCopied);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        fullPrayer,
                        style: GoogleFonts.notoSerif(
                          fontSize: 13,
                          height: 1.6,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? cs.primaryContainer : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? cs.primary : cs.outline,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.notoSans(
              fontSize: 11.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
