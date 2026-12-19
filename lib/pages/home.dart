import 'package:flutter/material.dart';
import 'package:operation_001/daily_prayer.dart';
import 'package:operation_001/daily_reading_model.dart';
import 'package:operation_001/daily_readings_screen.dart';
import 'package:operation_001/readings_service.dart';
import 'package:operation_001/widgets/gospel_of_the_day_card.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/quote.dart';
import 'package:operation_001/quote_service.dart';
import 'package:operation_001/dashboard_section.dart';
import 'package:operation_001/novena_section.dart';
import 'package:operation_001/novena_progress_card.dart';
import 'package:operation_001/novena_detail_screen.dart' hide NovenaData;
import 'package:operation_001/db_helper.dart';
import 'package:operation_001/novena_data.dart';
import 'package:operation_001/SavedQuotesScreen.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/lesson_navigator.dart';
import 'package:operation_001/widgets/app_drawer.dart';
import 'package:operation_001/widgets/app_toast.dart';
import 'package:operation_001/widgets/home_hero_wave.dart';
import 'package:operation_001/theme/home_palette.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/theme_tokens.dart';

class ActiveNovena {
  final String title;
  final String imagePath;

  ActiveNovena({required this.title, required this.imagePath});
}

class UserHome extends StatefulWidget {
  final String? targetPrayerTitle;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const UserHome({
    super.key,
    this.targetPrayerTitle,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  UserHomeState createState() => UserHomeState();
}

class UserHomeState extends State<UserHome>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Quote? todayQuote;
  bool isBookmarked = false;
  String? activeTargetPrayerTitle;
  final ReadingsService _readingsService = ReadingsService();
  late Future<DailyReading?> _todayGospelFuture;

  final List<ActiveNovena> novenaLibrary = [
    ActiveNovena(
      title: "Novena to the Sacred Heart of Jesus",
      imagePath: "assets/SacredHeart.jpg",
    ),
    ActiveNovena(title: "Divine Mercy Chaplet", imagePath: "assets/img_3.png"),
    ActiveNovena(
      title: "Novena to Our Lady of Loreto",
      imagePath: "assets/Marian & Sacred Apparitions/our lady of loreto.jpg",
    ),
    ActiveNovena(
      title: "Novena to Our Lady of Lourdes",
      imagePath: "assets/Marian & Sacred Apparitions/Our Lady of Lourdes.jpg",
    ),
    ActiveNovena(title: "Arch Angel Michael", imagePath: "assets/Michael.jpg"),
    ActiveNovena(title: "Holy Trinity", imagePath: "assets/Trinity.jpg"),
    ActiveNovena(title: "Pentecost", imagePath: "assets/Pentecost.jpg"),
    ActiveNovena(title: "Pope Leo", imagePath: "assets/Leo.jpg"),
  ];

  List<ActiveNovena> inProgressNovenas = [];
  List<ActiveNovena> completedNovenas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    activeTargetPrayerTitle = widget.targetPrayerTitle;
    _todayGospelFuture = _readingsService.getReadingForDate(DateTime.now());
    _loadInitialData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/hero_dome.jpg'), context);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void switchToDailyPrayers({String? targetPrayerTitle}) {
    if (targetPrayerTitle != null) {
      setState(() {
        activeTargetPrayerTitle = targetPrayerTitle;
      });
    }
    _tabController.animateTo(1);
  }

  void openCatechismLesson({
    required String title,
    required String jsonAssetPath,
    required String category,
  }) {
    final selectedLesson = NovenaCombo(
      text: title,
      imagePath: 'assets/Catechism/Prayer and The our father breakdown.jpg',
      category: category,
      jsonAsset: jsonAssetPath,
      tags: const ['Prayer', "Lord's Prayer", 'Gospel'],
    );

    LessonNavigator.open(context, selectedLesson);
  }

  Future<void> _loadInitialData() async {
    final loadedQuote = await QuoteService.getTodayQuote();
    bool bookmarkedStatus = false;

    bookmarkedStatus = await DatabaseHelper.instance.isQuoteFavorite(
      loadedQuote.text,
    );

    if (mounted) {
      setState(() {
        todayQuote = loadedQuote;
        isBookmarked = bookmarkedStatus;
      });
    }
    await _fetchAllNovenas();
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _todayGospelFuture = _readingsService.getReadingForDate(DateTime.now());
    });
    await _loadInitialData();
  }

  void _openGospelReader() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const DailyReadingsScreen(initialSection: ReadingSection.gospel),
      ),
    );
  }

  Future<void> _fetchAllNovenas() async {
    final activeOverview = await DatabaseHelper.instance
        .getActiveNovenasOverview();
    final completedOverview = await DatabaseHelper.instance
        .getCompletedNovenasOverview();

    if (mounted) {
      setState(() {
        inProgressNovenas = novenaLibrary.where((item) {
          return activeOverview.any(
            (map) => _isTitleMatch(item.title, map['title'] as String),
          );
        }).toList();

        completedNovenas = novenaLibrary.where((item) {
          return completedOverview.any(
            (map) => _isTitleMatch(item.title, map['title'] as String),
          );
        }).toList();

        isLoading = false;
      });
    }
  }

  bool _isTitleMatch(String libTitle, String dbTitle) {
    final cleanDb = dbTitle.trim().toLowerCase();
    final cleanLib = libTitle.trim().toLowerCase();
    return cleanDb == cleanLib ||
        cleanLib.contains(cleanDb) ||
        cleanDb.contains(cleanLib);
  }

  // ignore: unused_element
  String _getQuoteBackgroundImagePath() {
    int imageIndex = 1;

    if (todayQuote != null && todayQuote!.text.isNotEmpty) {
      final int charCodeSum = todayQuote!.text.codeUnits.reduce(
        (a, b) => a + b,
      );
      imageIndex = (charCodeSum % 20) + 1;
    } else {
      final now = DateTime.now();
      final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
      imageIndex = (dayOfYear % 20) + 1;
    }

    return 'assets/nature/nature $imageIndex.jpg';
  }

  String _getHeaderTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (todayQuote == null) return l10n.dailyReflection;

    final authorLower = todayQuote!.author.toLowerCase();

    if (authorLower.contains('gospel') ||
        authorLower.contains('matthew') ||
        authorLower.contains('mark') ||
        authorLower.contains('luke') ||
        authorLower.contains('john')) {
      return l10n.theHolyGospel;
    } else if (authorLower.contains('saint') ||
        authorLower.contains('st.') ||
        authorLower.contains('pope')) {
      return l10n.wordsOfSaints;
    }

    return l10n.dailyReflection;
  }

  Future<void> _toggleBookmark() async {
    if (todayQuote == null) return;
    final l10n = AppLocalizations.of(context);

    final newBookmarkState = !isBookmarked;

    if (newBookmarkState) {
      await DatabaseHelper.instance.insertFavoriteQuote(
        todayQuote!.text,
        todayQuote!.author,
      );
    } else {
      await DatabaseHelper.instance.removeFavoriteQuote(todayQuote!.text);
    }

    if (mounted) {
      setState(() {
        isBookmarked = newBookmarkState;
      });

      if (isBookmarked) {
        AppToast.success(context, l10n.savedQuoteSuccess);
      } else {
        AppToast.info(context, l10n.removedQuoteSuccess);
      }
    }
  }

  Future<void> _openNovenaDetail(ActiveNovena novena, {int? targetDay}) async {
    final l10n = AppLocalizations.of(context);
    final bool isCompleted = completedNovenas.any(
      (item) => _isTitleMatch(novena.title, item.title),
    );

    if (isCompleted && targetDay == null) {
      final bool? shouldRestart = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(l10n.novenaCompletedTitle),
            content: Text(l10n.novenaCompletedBody(novena.title)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.viewProgress),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.restartFresh),
              ),
            ],
          );
        },
      );

      if (shouldRestart == true) {
        await DatabaseHelper.instance.resetNovenaProgress(novena.title);
        if (mounted) {
          await _fetchAllNovenas();
        }
      }
    }

    if (!mounted) return;

    final days = NovenaData.getDaysForTitle(novena.title);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NovenaDetailScreen(
          title: novena.title,
          novenaImage: novena.imagePath,
          days: days,
          initialDay: targetDay ?? 1,
          autoStart: targetDay != null,
        ),
      ),
    );

    if (mounted) {
      await _fetchAllNovenas();
    }
  }

  Widget _buildNovenaAccordion({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<ActiveNovena> items,
    required Color headerColor,
    required bool isInitiallyExpanded,
  }) {
    final theme = Theme.of(context);

    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outline),
        ),
        color: HomePalette.card(context),
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: ValueKey('${title}_${items.length}'),
            initiallyExpanded: isInitiallyExpanded,
            leading: Icon(icon, color: headerColor),
            title: Text(
              '$title (${items.length})',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            children: items.map((novena) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: NovenaProgressCard(
                  novenaTitle: novena.title,
                  imagePath: novena.imagePath,
                  onCleared: _fetchAllNovenas,
                  onTap: () async {
                    await _openNovenaDetail(novena);
                  },
                  onPrayPressed: (targetDay) async {
                    await _openNovenaDetail(novena, targetDay: targetDay);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ac = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final heroBottomColor = isDark
        ? const Color(0xFF12263F)
        : const Color(0xFF1F4A75);

    final heroExpandedHeight = (MediaQuery.sizeOf(context).height * 0.35)
        .clamp(270.0, 310.0)
        .toDouble();

    final isAmharic = LanguageController.instance.isAmharic;

    // Single source of truth for the sheet/seam color.
    final Color sheet = HomePalette.page(context);

    return Scaffold(
      backgroundColor: sheet,
      drawer: AppNavigationDrawer(
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        edgeOffset: 100,
        color: theme.colorScheme.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              leading: Builder(
                builder: (context) => IconButton(
                  icon: Icon(Icons.menu_rounded, color: ac.onImage),
                  tooltip: 'Open Drawer',
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),
              ),
              title: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.bookmarks_rounded, color: ac.onImage),
                  tooltip: 'View Saved Quotes',
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SavedQuotesScreen(),
                      ),
                    );
                    _loadInitialData();
                  },
                ),
                IconButton(
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: ac.onImage,
                  ),
                  tooltip: 'Bookmark Quote',
                  onPressed: _toggleBookmark,
                ),
              ],
              expandedHeight: heroExpandedHeight,
              backgroundColor: context.cs.primary,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              pinned: true,
              stretch: true,
              flexibleSpace: Stack(
                fit: StackFit.expand,
                children: [
                  FlexibleSpaceBar(
                    collapseMode: CollapseMode.none,
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // (1) Solid base color
                        Container(color: heroBottomColor),
                        // (2) hero_dome.jpg photo asset
                        Image.asset(
                          'assets/images/hero_dome.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomRight,
                          cacheWidth: 1170,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: heroBottomColor),
                        ),
                        // (3) Left-to-right gradient #16385C at 0.92 (or +0.1 if text scale > 1.3) at 0%, 0.75 at 38%, 0.0 at 72%
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  const Color(0xFF16385C).withValues(
                                    alpha:
                                        (0.92 +
                                                (MediaQuery.textScalerOf(
                                                          context,
                                                        ).scale(1.0) >
                                                        1.3
                                                    ? 0.1
                                                    : 0.0))
                                            .clamp(0.0, 1.0),
                                  ),
                                  const Color(0xFF16385C).withValues(
                                    alpha:
                                        (0.75 +
                                                (MediaQuery.textScalerOf(
                                                          context,
                                                        ).scale(1.0) >
                                                        1.3
                                                    ? 0.1
                                                    : 0.0))
                                            .clamp(0.0, 1.0),
                                  ),
                                  const Color(
                                    0xFF16385C,
                                  ).withValues(alpha: 0.0),
                                  const Color(
                                    0xFF16385C,
                                  ).withValues(alpha: 0.0),
                                ],
                                stops: const [0.0, 0.38, 0.72, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // (4) Top-to-bottom gradient #16385C at 0.70 at 0%, 0.0 at 35%
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(
                                    0xFF16385C,
                                  ).withValues(alpha: 0.70),
                                  const Color(
                                    0xFF16385C,
                                  ).withValues(alpha: 0.0),
                                ],
                                stops: const [0.0, 0.35],
                              ),
                            ),
                          ),
                        ),
                        // (6) In dark mode add a black overlay at 0.25
                        if (isDark)
                          IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: Builder(
                            builder: (context) {
                              final settings = context
                                  .dependOnInheritedWidgetOfExactType<
                                    FlexibleSpaceBarSettings
                                  >();
                              final t = settings != null
                                  ? ((settings.maxExtent -
                                                settings.currentExtent) /
                                            (settings.maxExtent -
                                                settings.minExtent))
                                        .clamp(0.0, 1.0)
                                  : 0.0;
                              final quoteOpacity =
                                  (1.0 -
                                          const Interval(
                                            0.0,
                                            0.45,
                                            curve: Curves.easeIn,
                                          ).transform(t))
                                      .clamp(0.0, 1.0);
                              return Opacity(
                                opacity: quoteOpacity,
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    24,
                                    MediaQuery.paddingOf(context).top + 44,
                                    24,
                                    72,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.sizeOf(context).width *
                                            0.60,
                                      ),
                                      child: todayQuote == null
                                          ? Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              ),
                                            )
                                          : ListenableBuilder(
                                              listenable:
                                                  LanguageController.instance,
                                              builder: (context, _) {
                                                final isAmharicLang =
                                                    LanguageController
                                                        .instance
                                                        .isAmharic;
                                                final eyebrow = _getHeaderTitle(
                                                  context,
                                                );
                                                final textScale =
                                                    MediaQuery.textScalerOf(
                                                      context,
                                                    ).scale(1.0);
                                                final quoteFontSize =
                                                    textScale > 1.3
                                                    ? 15.0
                                                    : 17.0;

                                                return SingleChildScrollView(
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Container(
                                                            width: 16,
                                                            height: 2,
                                                            color: const Color(
                                                              0xFFC9A24A,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Flexible(
                                                            child: Text(
                                                              isAmharicLang
                                                                  ? eyebrow
                                                                  : eyebrow
                                                                        .toUpperCase(),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: theme.textTheme.labelSmall?.copyWith(
                                                                color:
                                                                    const Color(
                                                                      0xFFC9A24A,
                                                                    ),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 11.0,
                                                                letterSpacing:
                                                                    isAmharicLang
                                                                    ? 0
                                                                    : 1.4,
                                                                shadows: const [
                                                                  Shadow(
                                                                    blurRadius:
                                                                        4,
                                                                    color: Colors
                                                                        .black45,
                                                                    offset:
                                                                        Offset(
                                                                          0,
                                                                          1,
                                                                        ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Text(
                                                        '"${todayQuote!.getText(isAmharicLang)}"',
                                                        maxLines: 4,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: theme
                                                            .textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              height: 1.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              fontSize:
                                                                  quoteFontSize,
                                                              color:
                                                                  Colors.white,
                                                              fontStyle:
                                                                  isAmharicLang
                                                                  ? FontStyle
                                                                        .normal
                                                                  : FontStyle
                                                                        .italic,
                                                              shadows: const [
                                                                Shadow(
                                                                  blurRadius:
                                                                      6.0,
                                                                  color: Colors
                                                                      .black54,
                                                                  offset:
                                                                      Offset(
                                                                        0,
                                                                        1.5,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        '— ${todayQuote!.getAuthor(isAmharicLang)}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: theme
                                                            .textTheme
                                                            .labelLarge
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 13.5,
                                                              color:
                                                                  const Color(
                                                                    0xFFC9A24A,
                                                                  ),
                                                              shadows: const [
                                                                Shadow(
                                                                  blurRadius:
                                                                      4.0,
                                                                  color: Colors
                                                                      .black45,
                                                                  offset:
                                                                      Offset(
                                                                        0,
                                                                        1,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 56,
                    child: HomeHeroWave(height: 56, sheetColor: sheet),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GospelOfTheDayCard(
                  readingFuture: _todayGospelFuture,
                  onOpen: _openGospelReader,
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SegmentedTabControlDelegate(
                tabController: _tabController,
                isAmharic: isAmharic,
                isDark: isDark,
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedBuilder(
                animation: _tabController.animation!,
                builder: (context, child) {
                  final double animationValue = _tabController.animation!.value;
                  final bool isFirstTab = animationValue < 0.5;

                  return Column(
                    children: [
                      const SizedBox(height: 16),
                      if (isFirstTab) ...[
                        if (!isLoading) ...[
                          _buildNovenaAccordion(
                            context: context,
                            title: l10n.inProgressNovenas,
                            icon: Icons.hourglass_top_rounded,
                            items: inProgressNovenas,
                            headerColor: theme.colorScheme.primary,
                            isInitiallyExpanded: true,
                          ),
                          _buildNovenaAccordion(
                            context: context,
                            title: l10n.completedNovenas,
                            icon: Icons.check_circle_rounded,
                            items: completedNovenas,
                            headerColor: ac.success,
                            isInitiallyExpanded: false,
                          ),
                        ],
                        const SizedBox(height: 12),
                        NovenaSection(onNovenaChanged: _fetchAllNovenas),
                      ] else ...[
                        const SizedBox(height: 20),
                        Dailyprayer(
                          initialPrayerTitle: activeTargetPrayerTitle,
                        ),
                        const SizedBox(height: 40),
                      ],
                      const SizedBox(height: 24),
                      const DashboardSection(),
                      const SizedBox(height: 100),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedTabControlDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  final bool isAmharic;
  final bool isDark;

  _SegmentedTabControlDelegate({
    required this.tabController,
    required this.isAmharic,
    required this.isDark,
  });

  @override
  double get minExtent => 68.0;

  @override
  double get maxExtent => 68.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isPinned = shrinkOffset > 0 || overlapsContent;

    final trackColor = HomePalette.track(context);
    final trackBorderColor = const Color(0xFFC9A24A).withValues(alpha: 0.4);
    final hairlineColor = const Color(0xFFC9A24A).withValues(alpha: 0.3);

    return Container(
      height: 68.0,
      decoration: BoxDecoration(
        color: isPinned ? HomePalette.page(context) : Colors.transparent,
        border: isPinned
            ? Border(bottom: BorderSide(color: hairlineColor, width: 1.0))
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Container(
        height: 52.0,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: trackBorderColor, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: AnimatedBuilder(
          animation: tabController.animation!,
          builder: (context, _) {
            final animationValue = tabController.animation!.value;
            return LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth;
                final segmentWidth = trackWidth / 2;
                final indicatorLeft = animationValue * segmentWidth;

                return Stack(
                  children: [
                    Positioned(
                      left: indicatorLeft,
                      top: 0,
                      bottom: 0,
                      width: segmentWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1F4A75), Color(0xFF2E5C8A)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF1F4A75,
                              ).withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: const Border(
                            bottom: BorderSide(
                              color: Color(0xFFC9A24A),
                              width: 2.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSegmentButton(
                            context: context,
                            index: 0,
                            icon: Icons.church_rounded,
                            label: isAmharic ? "መንፈሳዊ" : "Spiritual",
                            isSelected: animationValue < 0.5,
                            isSun: false,
                          ),
                        ),
                        Expanded(
                          child: _buildSegmentButton(
                            context: context,
                            index: 1,
                            icon: Icons.wb_sunny_rounded,
                            label: isAmharic ? "ጸሎቶች" : "Prayers",
                            isSelected: animationValue >= 0.5,
                            isSun: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSegmentButton({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
    required bool isSun,
  }) {
    final unselectedTextColor = isDark
        ? const Color(0xFFF1ECDF)
        : const Color(0xFF1F4A75);

    final iconColor = isSelected
        ? Colors.white
        : (isSun ? const Color(0xFFC9A24A) : unselectedTextColor);

    final textColor = isSelected ? Colors.white : unselectedTextColor;

    return Semantics(
      selected: isSelected,
      label: label,
      button: true,
      child: InkWell(
        onTap: () {
          tabController.animateTo(
            index,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          );
        },
        borderRadius: BorderRadius.circular(25),
        child: Container(
          height: 52.0,
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SegmentedTabControlDelegate oldDelegate) {
    return oldDelegate.tabController != tabController ||
        oldDelegate.isAmharic != isAmharic ||
        oldDelegate.isDark != isDark;
  }
}
