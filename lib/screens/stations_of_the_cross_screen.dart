import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/data/stations_data.dart';
import 'package:operation_001/theme.dart';

/// Full-screen interactive Stations of the Cross experience.
/// Navigates through Opening Prayers → 14 Stations → Concluding Prayers.
/// Supports -A / -B scripture alternatives and bilingual toggle.
class StationsOfTheCrossScreen extends StatefulWidget {
  const StationsOfTheCrossScreen({super.key});

  @override
  State<StationsOfTheCrossScreen> createState() =>
      _StationsOfTheCrossScreenState();
}

class _StationsOfTheCrossScreenState extends State<StationsOfTheCrossScreen> {
  late List<StationGroup> _groups;

  /// Index into [_groups] — 0 = opening, 1-14 = stations, 15 = concluding
  int _groupIndex = 0;

  /// 'A' or 'B' — the currently selected scripture alternative
  String _altGroup = 'A';

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _groups = allStationGroups;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ── Convenience getters ────────────────────────────────────────────────────

  StationGroup get _current => _groups[_groupIndex];
  bool get _isFirst => _groupIndex == 0;
  bool get _isLast => _groupIndex == _groups.length - 1;

  bool get _hasAlternatives =>
      _current.lines.any((l) => l.alternativeGroup != null);

  /// Lines to display — strips out the alternative not currently selected
  List<StationLine> get _visibleLines {
    return _current.lines.where((l) {
      if (l.alternativeGroup == null) return true;
      return l.alternativeGroup == _altGroup;
    }).toList();
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void _goTo(int index) {
    if (index < 0 || index >= _groups.length) return;
    setState(() {
      _groupIndex = index;
      _altGroup = 'A'; // reset to reading A on new station
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _previous() => _goTo(_groupIndex - 1);
  void _next() => _goTo(_groupIndex + 1);

  Color _roleColor(String? role, ColorScheme cs) {
    switch (role) {
      case 'PD':
        return cs.primary;
      case 'PE':
        return cs.secondary;
      case 'ALL':
        return cs.tertiary;
      default:
        return cs.onSurfaceVariant;
    }
  }

  String _roleLabel(String? role, bool isAmharic) {
    if (isAmharic) {
      switch (role) {
        case 'PD':
          return 'ቄ/ዲ';
        case 'PE':
          return 'ሕዝብ';
        case 'ALL':
          return 'ሁሉ';
        default:
          return '';
      }
    } else {
      switch (role) {
        case 'PD':
          return 'PD';
        case 'PE':
          return 'People';
        case 'ALL':
          return 'All';
        default:
          return '';
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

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
          appBar: _buildAppBar(cs, isDark, isAmharic),
          body: Column(
            children: [
              _buildProgressBar(cs),
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    if (_current.imageAssetPath != null)
                      _buildArtworkFrame(_current, cs, isAmharic, isDark),
                    _buildGroupHeader(cs, isAmharic),
                    if (_hasAlternatives) _buildAltToggle(cs, isAmharic),
                    const SizedBox(height: 8),
                    ..._visibleLines.map(
                      (line) => _buildLine(line, cs, isAmharic),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildNavBar(cs, isDark, isAmharic),
        );
      },
    );
  }

  AppBar _buildAppBar(ColorScheme cs, bool isDark, bool isAmharic) {
    return AppBar(
      elevation: 0,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAmharic ? 'ፍኖተ መስቀል' : 'Stations of the Cross',
            style: GoogleFonts.notoSerif(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          Text(
            isAmharic ? 'ክሕማ / CLC Ethiopia' : 'CLC Ethiopia / ክሕማ',
            style: GoogleFonts.notoSans(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        // Station selector bottom sheet
        IconButton(
          icon: const Icon(Icons.format_list_numbered_rounded),
          tooltip: isAmharic ? 'ማረፊያዎች' : 'Jump to station',
          onPressed: () => _showJumpSheet(cs, isAmharic),
        ),
      ],
    );
  }

  Widget _buildProgressBar(ColorScheme cs) {
    final progress = (_groupIndex + 1) / _groups.length;
    return Container(
      height: 3,
      color: cs.surfaceContainerHighest,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(color: cs.primary),
      ),
    );
  }

  Widget _buildArtworkFrame(
    StationGroup g,
    ColorScheme cs,
    bool isAmharic,
    bool isDark,
  ) {
    final assetPath = g.imageAssetPath;
    if (assetPath == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildArtworkPlaceholder(g, cs, isAmharic, isDark);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildArtworkPlaceholder(
    StationGroup g,
    ColorScheme cs,
    bool isAmharic,
    bool isDark,
  ) {
    final stationNumber = g.number ?? 1;
    final roman = _romanNumeral(stationNumber);

    return Container(
      color: cs.surfaceContainerHigh,
      padding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle background cross watermark
          Positioned(
            right: -10,
            bottom: -15,
            child: Icon(
              Icons.church_rounded,
              size: 110,
              color: cs.primary.withValues(alpha: isDark ? 0.05 : 0.04),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Badge with Roman numeral & Cross icon
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.church_rounded, size: 15, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(
                      roman,
                      style: GoogleFonts.notoSerif(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Placeholder label
              Text(
                isAmharic ? 'የማረፊያው ሥዕል ቦታ' : 'Station Artwork Placeholder',
                style: GoogleFonts.notoSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isAmharic ? '$stationNumberኛ ማረፊያ' : 'Station $stationNumber',
                style: GoogleFonts.notoSerif(
                  fontSize: 11,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _romanNumeral(int n) {
    const numerals = [
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
      'XII',
      'XIII',
      'XIV',
    ];
    if (n >= 1 && n <= numerals.length) return numerals[n - 1];
    return '$n';
  }

  Widget _buildGroupHeader(ColorScheme cs, bool isAmharic) {
    final g = _current;
    final isStation = g.type == 'station';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isStation)
            Text(
              isAmharic ? '${g.number}ኛ ማረፊያ' : 'Station ${g.number} of 14',
              style: GoogleFonts.notoSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: cs.primary,
                letterSpacing: 0.5,
              ),
            ),
          if (isStation) const SizedBox(height: 4),
          Text(
            isAmharic ? g.titleAm : g.titleEn,
            style: GoogleFonts.notoSerif(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAltToggle(ColorScheme cs, bool isAmharic) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            isAmharic ? 'ምንባብ፡' : 'Reading:',
            style: GoogleFonts.notoSans(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          _AltChip(
            label: isAmharic ? 'ምንባብ ሀ' : 'Reading A',
            selected: _altGroup == 'A',
            cs: cs,
            onTap: () => setState(() => _altGroup = 'A'),
          ),
          const SizedBox(width: 6),
          _AltChip(
            label: isAmharic ? 'ምንባብ ለ' : 'Reading B',
            selected: _altGroup == 'B',
            cs: cs,
            onTap: () => setState(() => _altGroup = 'B'),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(StationLine line, ColorScheme cs, bool isAmharic) {
    final text = isAmharic ? line.amharic : line.english;

    if (line.isHymn) {
      return _HymnCard(text: text, cs: cs);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (line.role != null) ...[
            _RoleBadge(
              label: _roleLabel(line.role, isAmharic),
              color: _roleColor(line.role, cs),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.notoSerif(
                fontSize: 15,
                fontWeight: line.role == 'PE' || line.role == 'ALL'
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: line.role == 'PE'
                    ? cs.primary
                    : line.role == 'ALL'
                    ? cs.tertiary
                    : cs.onSurface,
                height: 1.65,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar(ColorScheme cs, bool isDark, bool isAmharic) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: cs.shadow.withValues(alpha: isDark ? 0.3 : 0.08),
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Previous
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isFirst ? null : _previous,
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                  label: Text(isAmharic ? 'ቀዳሚ' : 'Previous'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.primary,
                    side: BorderSide(color: cs.primary.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Station count pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_groupIndex + 1} / ${_groups.length}',
                  style: GoogleFonts.notoSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Next
              Expanded(
                child: _isLast
                    ? ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.check_circle_rounded, size: 16),
                        label: Text(isAmharic ? 'ተጠናቀቀ' : 'Finished'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: _next,
                        icon: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                        label: Text(isAmharic ? 'ቀጣይ' : 'Next'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showJumpSheet(ColorScheme cs, bool isAmharic) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).containerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Container(
          decoration: BoxDecoration(
            color: AppColors.of(context).containerHigh,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  isAmharic ? 'ማረፊያ ይምረጡ' : 'Jump to Section',
                  style: GoogleFonts.notoSerif(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  itemCount: _groups.length,
                  itemBuilder: (_, i) {
                    final g = _groups[i];
                    final isCurrent = i == _groupIndex;
                    return ListTile(
                      selected: isCurrent,
                      selectedTileColor: cs.primaryContainer.withValues(
                        alpha: 0.3,
                      ),
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: isCurrent
                            ? cs.primary
                            : cs.surfaceContainerHighest,
                        child: Text(
                          g.type == 'station'
                              ? '${g.number}'
                              : g.type == 'opening'
                              ? '✦'
                              : '✝',
                          style: TextStyle(
                            fontSize: 12,
                            color: isCurrent
                                ? cs.onPrimary
                                : cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        isAmharic ? g.titleAm : g.titleEn,
                        style: GoogleFonts.notoSerif(
                          fontSize: 14,
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isCurrent ? cs.primary : cs.onSurface,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _goTo(i);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Supporting widgets ───────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _RoleBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox(width: 46);
    return Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.8),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.notoSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _HymnCard extends StatelessWidget {
  final String text;
  final ColorScheme cs;

  const _HymnCard({required this.text, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(blurRadius: 6, color: cs.secondary.withValues(alpha: 0.08)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.music_note_rounded,
            size: 16,
            color: cs.secondary.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.notoSerifEthiopic(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: cs.onSurface.withValues(alpha: 0.85),
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AltChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _AltChip({
    required this.label,
    required this.selected,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? cs.primary : cs.outline,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.notoSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
