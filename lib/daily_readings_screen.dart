import 'package:flutter/material.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/core/constants.dart';
import 'package:operation_001/daily_reading_model.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/readings_service.dart';
import 'package:operation_001/theme_tokens.dart';
import 'package:operation_001/utils/liturgical_color.dart';
import 'package:operation_001/widgets/amharic_readings_coming_soon_note.dart';

/// Sections of the daily readings that the reader can be asked to focus.
enum ReadingSection { firstReading, psalm, secondReading, gospel }

class DailyReadingsScreen extends StatefulWidget {
  final bool scrollToGospel;
  final bool openCalendarOnLaunch;
  final ReadingSection? initialSection;

  const DailyReadingsScreen({
    super.key,
    this.scrollToGospel = false,
    this.openCalendarOnLaunch = false,
    this.initialSection,
  });

  @override
  State<DailyReadingsScreen> createState() => _DailyReadingsScreenState();
}

class _DailyReadingsScreenState extends State<DailyReadingsScreen> {
  final ReadingsService _readingsService = ReadingsService();
  final GlobalKey _contentScrollKey = GlobalKey();
  final Map<ReadingSection, GlobalKey> _sectionKeys = {
    ReadingSection.firstReading: GlobalKey(),
    ReadingSection.psalm: GlobalKey(),
    ReadingSection.secondReading: GlobalKey(),
    ReadingSection.gospel: GlobalKey(),
  };

  DateTime _selectedDate = DateTime.now();
  late Future<DailyReading?> _readingFuture;
  late ScrollController _scrollController;
  late ScrollController _contentScrollController;

  final double _itemWidth = 68.0;
  bool _launchIntentsHandled = false;

  ReadingSection? _selectedSection;
  ReadingSection? _pendingInitialSection;
  bool _initialSectionScheduled = false;
  bool _suppressSelectionSync = false;
  double _chipHeaderExtent = 56.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _contentScrollController = ScrollController()
      ..addListener(_handleContentScroll);
    _pendingInitialSection =
        widget.initialSection ??
        (widget.scrollToGospel ? ReadingSection.gospel : null);
    _loadReading();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToDateIndex(7);
      _handleLaunchIntents();
    });
  }

  @override
  void dispose() {
    _contentScrollController
      ..removeListener(_handleContentScroll)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleLaunchIntents() async {
    if (_launchIntentsHandled || !mounted) return;
    _launchIntentsHandled = true;

    // Wait for route transition animation to finish
    final animation = ModalRoute.of(context)?.animation;
    if (animation != null && animation.status != AnimationStatus.completed) {
      await animation;
      if (!mounted) return;
    }

    if (widget.openCalendarOnLaunch) {
      await _selectDateFromCalendar();
    }
  }

  void _handleContentScroll() {
    if (!mounted || _suppressSelectionSync) return;
    if (!_contentScrollController.hasClients) return;

    final scrollContext = _contentScrollKey.currentContext;
    if (scrollContext == null) return;
    final viewportBox = scrollContext.findRenderObject() as RenderBox?;
    if (viewportBox == null) return;

    final threshold =
        viewportBox.localToGlobal(Offset.zero).dy + _chipHeaderExtent + 12;
    final position = _contentScrollController.position;
    ReadingSection? active;

    if (position.pixels >= position.maxScrollExtent - 1) {
      for (final section in ReadingSection.values.reversed) {
        if (_sectionKeys[section]!.currentContext != null) {
          active = section;
          break;
        }
      }
    } else {
      for (final section in ReadingSection.values) {
        final ctx = _sectionKeys[section]!.currentContext;
        if (ctx == null) continue;
        final box = ctx.findRenderObject() as RenderBox?;
        if (box == null) continue;
        if (box.localToGlobal(Offset.zero).dy <= threshold) {
          active = section;
        }
      }
    }

    if (active != null && active != _selectedSection) {
      setState(() => _selectedSection = active);
    }
  }

  Future<void> _scrollToSection(ReadingSection section) async {
    if (_selectedSection != section) {
      setState(() => _selectedSection = section);
    }

    if (!_contentScrollController.hasClients) return;
    final ctx = _sectionKeys[section]!.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final scrollContext = _contentScrollKey.currentContext;
    final viewportBox = scrollContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null) return;

    final position = _contentScrollController.position;
    final delta =
        box.localToGlobal(Offset.zero).dy -
        viewportBox.localToGlobal(Offset.zero).dy -
        _chipHeaderExtent -
        8;
    final target = (position.pixels + delta)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();

    _suppressSelectionSync = true;
    try {
      await _contentScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      _suppressSelectionSync = false;
    }
  }

  ReadingSection _resolveSection(ReadingSection target) {
    if (_sectionKeys[target]!.currentContext != null) return target;
    for (final section in ReadingSection.values) {
      if (_sectionKeys[section]!.currentContext != null) return section;
    }
    return target;
  }

  void _scheduleInitialSectionIfNeeded() {
    if (_initialSectionScheduled) return;
    final target = _pendingInitialSection;
    if (target == null) return;
    _initialSectionScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToSection(_resolveSection(target));
    });
  }

  List<ReadingSection> _sectionsFor(DailyReading reading, String langCode) {
    final sections = <ReadingSection>[];
    if (reading.getFirstReadingText(langCode).trim().isNotEmpty) {
      sections.add(ReadingSection.firstReading);
    }
    if (reading.getPsalmText(langCode).trim().isNotEmpty) {
      sections.add(ReadingSection.psalm);
    }
    final secondText = reading.getSecondReadingText(langCode);
    if (secondText != null && secondText.trim().isNotEmpty) {
      sections.add(ReadingSection.secondReading);
    }
    if (reading.getGospelText(langCode).trim().isNotEmpty) {
      sections.add(ReadingSection.gospel);
    }
    if (sections.isEmpty) sections.add(ReadingSection.firstReading);
    return sections;
  }

  double _chipHeaderExtentFor(BuildContext context) {
    final labelHeight = MediaQuery.textScalerOf(context).scale(12) * 1.5;
    return (labelHeight + 36).clamp(56.0, 160.0).toDouble();
  }

  String _sectionLabel(ReadingSection section, AppLocalizations l10n) {
    switch (section) {
      case ReadingSection.firstReading:
        return l10n.firstReading;
      case ReadingSection.psalm:
        return l10n.psalm;
      case ReadingSection.secondReading:
        return l10n.secondReading;
      case ReadingSection.gospel:
        return l10n.gospel;
    }
  }

  Widget _buildSectionChips(
    BuildContext context,
    List<ReadingSection> sections,
    ReadingSection selected,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buildSectionChip(
                context,
                section: sections[i],
                label: _sectionLabel(sections[i], l10n),
                selected: sections[i] == selected,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionChip(
    BuildContext context, {
    required ReadingSection section,
    required String label,
    required bool selected,
  }) {
    final app = context.app;
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = selected ? colorScheme.onPrimary : app.goldReadable;
    final background = selected ? colorScheme.primary : colorScheme.surface;
    final borderColor = selected ? colorScheme.primary : app.goldDecorative;
    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _scrollToSection(section),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }

  void _scrollToDateIndex(int index) {
    if (!_scrollController.hasClients) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset =
        (index * _itemWidth) - (screenWidth / 2) + (_itemWidth / 2);

    _scrollController.animateTo(
      targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _loadReading() {
    setState(() {
      _readingFuture = _readingsService.getReadingForDate(_selectedDate);
    });
  }

  Future<void> _selectDateFromCalendar() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(data: Theme.of(context), child: child!);
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedSection = ReadingSection.firstReading;
      });
      if (_contentScrollController.hasClients) {
        _contentScrollController.jumpTo(0);
      }
      _loadReading();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, child) {
        final isAmharic = LanguageController.instance.isAmharic;
        final langCode = isAmharic ? 'am' : 'en';

        return Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            title: Text(
              isAmharic ? "ዕለታዊ የቅዱስ መስዋዕት ንባቦች" : "Daily Mass Readings",
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_month_rounded),
                tooltip: isAmharic ? 'ቀን ይምረጡ' : 'Pick Date',
                onPressed: _selectDateFromCalendar,
              ),
            ],
          ),
          body: Column(
            children: [
              _buildDatePickerStrip(colorScheme, isAmharic),
              Expanded(
                child: FutureBuilder<DailyReading?>(
                  future: _readingFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                      );
                    }

                    if (snapshot.hasError || snapshot.data == null) {
                      return _buildOfflineErrorWidget(theme, isAmharic);
                    }

                    final reading = snapshot.data!;
                    final l10n = AppLocalizations.of(context);
                    final liturgicalColor = liturgicalColorForDate(
                      _selectedDate,
                    );
                    final accentColor = liturgicalColorTints[liturgicalColor]!
                        .resolve(theme.brightness);
                    final sections = _sectionsFor(reading, langCode);
                    final selected =
                        _selectedSection != null &&
                            sections.contains(_selectedSection)
                        ? _selectedSection!
                        : sections.first;
                    _chipHeaderExtent = _chipHeaderExtentFor(context);
                    _scheduleInitialSectionIfNeeded();

                    return CustomScrollView(
                      key: _contentScrollKey,
                      controller: _contentScrollController,
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildLiturgicalHeader(
                                  reading,
                                  accentColor,
                                  theme,
                                  langCode,
                                  liturgicalColorName(liturgicalColor, l10n),
                                ),
                                if (isAmharic && !amharicReadingsAvailable) ...[
                                  const SizedBox(height: 12),
                                  const AmharicReadingsComingSoonNote(),
                                ],
                              ],
                            ),
                          ),
                        ),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _SectionChipsHeaderDelegate(
                            extent: _chipHeaderExtent,
                            child: _buildSectionChips(
                              context,
                              sections,
                              selected,
                              l10n,
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                KeyedSubtree(
                                  key:
                                      _sectionKeys[ReadingSection.firstReading],
                                  child: _buildReadingCard(
                                    title: reading.getFirstReadingTitle(
                                      langCode,
                                    ),
                                    text: reading.getFirstReadingText(langCode),
                                    accentColor: accentColor,
                                    theme: theme,
                                  ),
                                ),
                                KeyedSubtree(
                                  key: _sectionKeys[ReadingSection.psalm],
                                  child: _buildPsalmCard(
                                    reading,
                                    accentColor,
                                    theme,
                                    langCode,
                                  ),
                                ),
                                if (sections.contains(
                                  ReadingSection.secondReading,
                                ))
                                  KeyedSubtree(
                                    key:
                                        _sectionKeys[ReadingSection
                                            .secondReading],
                                    child: _buildReadingCard(
                                      title:
                                          reading.getSecondReadingTitle(
                                            langCode,
                                          ) ??
                                          '',
                                      text:
                                          reading.getSecondReadingText(
                                            langCode,
                                          ) ??
                                          '',
                                      accentColor: accentColor,
                                      theme: theme,
                                    ),
                                  ),
                                KeyedSubtree(
                                  key: _sectionKeys[ReadingSection.gospel],
                                  child: _buildGospelCard(
                                    reading,
                                    accentColor,
                                    theme,
                                    langCode,
                                    isAmharic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildDatePickerStrip(ColorScheme colorScheme, bool isAmharic) {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: 15,
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index - 7));
          final isSelected =
              date.day == _selectedDate.day &&
              date.month == _selectedDate.month &&
              date.year == _selectedDate.year;

          return SizedBox(
            width: _itemWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (date == _selectedDate) return;
                    setState(() {
                      _selectedDate = date;
                      _selectedSection = ReadingSection.firstReading;
                    });
                    if (_contentScrollController.hasClients) {
                      _contentScrollController.jumpTo(0);
                    }
                    _scrollToDateIndex(index);
                    _loadReading();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest.withValues(
                              alpha: 0.3,
                            ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outline.withValues(alpha: 0.2),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getDayAbbreviation(date.weekday, isAmharic),
                          style: TextStyle(
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${date.day}",
                          style: TextStyle(
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLiturgicalHeader(
    DailyReading reading,
    Color accentColor,
    ThemeData theme,
    String langCode,
    String colorName,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accentColor.withValues(alpha: 0.12),
          theme.colorScheme.surface,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: accentColor, radius: 5),
              const SizedBox(width: 8),
              Text(
                colorName.toUpperCase(),
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            reading.getLiturgicalTitle(langCode),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard({
    required String title,
    required String text,
    required Color accentColor,
    required ThemeData theme,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accentColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 20),
          Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildPsalmCard(
    DailyReading reading,
    Color accentColor,
    ThemeData theme,
    String langCode,
  ) {
    final isAmharic = langCode == 'am';
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAmharic ? "ምላሽ መዝሙር" : "Responsorial Psalm",
            style: TextStyle(
              color: accentColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            reading.getPsalmResponse(langCode),
            style: TextStyle(
              color: theme.colorScheme.secondary,
              fontSize: 15,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 20),
          Text(
            reading.getPsalmText(langCode),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildGospelCard(
    DailyReading reading,
    Color accentColor,
    ThemeData theme,
    String langCode,
    bool isAmharic,
  ) {
    final gospelAccl = reading.getGospelAcclamation(langCode);
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.secondary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (gospelAccl != null && gospelAccl.isNotEmpty) ...[
            Text(
              isAmharic ? "የወንጌል ምስጋና" : "Gospel Acclamation",
              style: TextStyle(
                color: theme.colorScheme.secondary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              gospelAccl,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 20),
          ],
          Text(
            reading.getGospelTitle(langCode),
            style: TextStyle(
              color: theme.colorScheme.secondary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 20),
          Text(
            reading.getGospelText(langCode),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineErrorWidget(ThemeData theme, bool isAmharic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 60,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              isAmharic ? "ከመስመር ውጭ ንባቦች የሉም" : "No Readings Available Offline",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAmharic
                  ? "ለዚህ ቀን ንባቦች ከኢንተርኔት ጋር ይገናኙ።"
                  : "Connect to the internet to download readings for this date.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadReading,
              icon: const Icon(Icons.refresh),
              label: Text(isAmharic ? "እንደገና ሞክር" : "Retry"),
            ),
          ],
        ),
      ),
    );
  }

  String _getDayAbbreviation(int weekday, bool isAmharic) {
    if (isAmharic) {
      const daysAm = ['ሰኞ', 'ማክሰ', 'ዕሮብ', 'ሐሙስ', 'አርብ', 'ቅዳሜ', 'እሑድ'];
      return daysAm[weekday - 1];
    }
    const daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return daysEn[weekday - 1];
  }
}

class _SectionChipsHeaderDelegate extends SliverPersistentHeaderDelegate {
  _SectionChipsHeaderDelegate({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: extent, child: child);
  }

  @override
  bool shouldRebuild(covariant _SectionChipsHeaderDelegate oldDelegate) {
    return oldDelegate.extent != extent || oldDelegate.child != child;
  }
}
