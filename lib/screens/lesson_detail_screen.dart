import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/language_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson_block.dart';
import '../models/lesson_note.dart';
import '../novena_combo.dart';
import '../repositories/lesson_note_repository.dart';
import '../repositories/lesson_repository.dart';
import '../theme.dart';
import '../theme_tokens.dart';
import '../widgets/app_toast.dart';
import '../widgets/lesson_block_widget.dart';
import '../widgets/lesson_notes_sheet.dart';

class LessonDetailScreen extends StatefulWidget {
  final NovenaCombo lessonItem;

  /// When set, the reader scrolls this content block into view after the
  /// lesson loads. Used by "Open lesson" from a note.
  final int? initialBlockIndex;

  const LessonDetailScreen({
    super.key,
    required this.lessonItem,
    this.initialBlockIndex,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  late Future<Lesson?> _lessonFuture;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _collapseProgress = ValueNotifier<double>(0.0);
  final Map<int, GlobalKey> _blockKeys = <int, GlobalKey>{};

  int _lessonNoteCount = 0;
  double _textScale = 1.0;
  double _collapseExtent = 260.0;
  bool _didAutoScroll = false;
  int? _selectedBlockIndex;
  double? _actionBarTop;
  int? _pulseBlockIndex;
  Timer? _pulseTimer;
  String? _failedImagePath;

  static const double _minTextScale = 0.85;
  static const double _maxTextScale = 1.5;
  static const double _textScaleStep = 0.1;

  @override
  void initState() {
    super.initState();
    final assetPath = widget.lessonItem.jsonAsset;
    _lessonFuture = (assetPath != null && assetPath.isNotEmpty)
        ? LessonRepository.instance.loadLesson(assetPath)
        : Future<Lesson?>.value(null);
    _scrollController.addListener(_handleScroll);
    LessonNoteRepository.instance.addListener(_onNotesChanged);
    _loadNote();
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    LessonNoteRepository.instance.removeListener(_onNotesChanged);
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _collapseProgress.dispose();
    super.dispose();
  }

  void _onNotesChanged() {
    if (!mounted) return;
    setState(() => _lessonNoteCount = _countLessonNotes());
  }

  void _handleScroll() {
    _updateCollapseProgress();
    if (_selectedBlockIndex == null) return;
    setState(() {
      _selectedBlockIndex = null;
      _actionBarTop = null;
    });
  }

  void _updateCollapseProgress() {
    if (!mounted || !_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final ratio = (offset / _collapseExtent).clamp(0.0, 1.0);
    if ((ratio - _collapseProgress.value).abs() > 0.002) {
      _collapseProgress.value = ratio;
    }
  }

  String get _lessonId {
    final assetPath = widget.lessonItem.jsonAsset;
    if (assetPath != null && assetPath.isNotEmpty) {
      return assetPath;
    }
    return widget.lessonItem.text;
  }

  Future<void> _loadNote() async {
    try {
      final repository = LessonNoteRepository.instance;
      await repository.load();
      await _migrateLegacyNote(repository);
      if (!mounted) return;
      setState(() => _lessonNoteCount = _countLessonNotes());
    } catch (_) {}
  }

  int _countLessonNotes() {
    return LessonNoteRepository.instance.notes
        .where((note) => note.lessonId == _lessonId)
        .length;
  }

  /// Imports the single-string note used by older builds, if present, then
  /// removes the legacy preference so it is not imported twice.
  Future<LessonNote?> _migrateLegacyNote(
    LessonNoteRepository repository,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacyKey = 'lesson_note_$_lessonId';
      final legacy = prefs.getString(legacyKey)?.trim();
      if (legacy == null || legacy.isEmpty) return null;
      final note = await repository.addNote(
        lessonId: _lessonId,
        lessonTitle: widget.lessonItem.text,
        lessonTitleAm: widget.lessonItem.titleAm,
        body: legacy,
      );
      await prefs.remove(legacyKey);
      return note;
    } catch (_) {
      return null;
    }
  }

  Future<void> _scrollToBlock(int index, {bool pulse = false}) async {
    final blockContext = _blockKeys[index]?.currentContext;
    if (blockContext == null) return;
    await Scrollable.ensureVisible(
      blockContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.12,
    );
    if (!mounted || !pulse) return;
    _pulseBlock(index);
  }

  void _pulseBlock(int index) {
    _pulseTimer?.cancel();
    setState(() => _pulseBlockIndex = index);
    _pulseTimer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() => _pulseBlockIndex = null);
    });
  }

  void _selectBlock(int index) {
    setState(() {
      _selectedBlockIndex = index;
      _actionBarTop = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _positionActionBar(index);
    });
  }

  void _positionActionBar(int index) {
    final box = _blockKeys[index]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    final viewport = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    const barHeight = 48.0;
    final safeTop = padding.top + 8;
    final safeBottom = viewport.height - padding.bottom - barHeight - 8;
    final above = origin.dy - barHeight - 10;
    final below = origin.dy + box.size.height + 10;
    final top = (above >= safeTop ? above : below).clamp(
      safeTop,
      safeBottom > safeTop ? safeBottom : safeTop,
    );
    if (!mounted) return;
    setState(() => _actionBarTop = top);
  }

  void _clearBlockSelection() {
    if (_selectedBlockIndex == null && _actionBarTop == null) return;
    setState(() {
      _selectedBlockIndex = null;
      _actionBarTop = null;
    });
  }

  Future<bool> _ensureNotesLoaded() async {
    final repository = LessonNoteRepository.instance;
    try {
      if (!repository.isLoaded) {
        await repository.load();
      }
      if (mounted) {
        setState(() => _lessonNoteCount = _countLessonNotes());
      }
      return true;
    } catch (_) {
      if (mounted) {
        AppToast.error(
          context,
          LanguageController.instance.isAmharic
              ? 'ማስታወሻ መክፈት አልተቻለም።'
              : 'Could not open notes.',
        );
      }
      return false;
    }
  }

  Future<void> _openNotesSheet({
    LessonNote? initialNote,
    bool startNew = false,
    int? draftBlockIndex,
    String? draftQuote,
  }) async {
    if (!await _ensureNotesLoaded() || !mounted) return;
    _clearBlockSelection();
    await showLessonNotesSheet(
      context,
      repository: LessonNoteRepository.instance,
      lessonId: _lessonId,
      lessonTitle: widget.lessonItem.text,
      lessonTitleAm: widget.lessonItem.titleAm,
      initialNote: initialNote,
      startNew: startNew,
      draftBlockIndex: draftBlockIndex,
      draftQuote: draftQuote,
    );
    if (!mounted) return;
    setState(() => _lessonNoteCount = _countLessonNotes());
  }

  Future<void> _openNewBlockNote(int index, LessonBlock block) async {
    final quote = blockPlainText(block).trim();
    await _openNotesSheet(
      startNew: true,
      draftBlockIndex: index,
      draftQuote: quote.isEmpty ? null : quote,
    );
  }

  Future<void> _openBlockNotes(int index, LessonBlock block) async {
    if (!await _ensureNotesLoaded() || !mounted) return;
    final notes = LessonNoteRepository.instance.notesForBlock(_lessonId, index);
    final quote = blockPlainText(block).trim();
    await _openNotesSheet(
      initialNote: notes.isEmpty ? null : notes.first,
      startNew: notes.isEmpty,
      draftBlockIndex: index,
      draftQuote: quote.isEmpty ? null : quote,
    );
  }

  Future<void> _copyBlock(LessonBlock block) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: blockShareText(block)));
    if (!mounted) return;
    _clearBlockSelection();
    AppToast.success(context, l10n.toastCopied);
  }

  Future<void> _shareBlock(LessonBlock block) async {
    final l10n = AppLocalizations.of(context);
    _clearBlockSelection();
    try {
      await Share.share(blockShareText(block));
    } catch (_) {
      if (!mounted) return;
      AppToast.error(context, l10n.blockShareFailed);
    }
  }

  void _increaseTextScale() {
    _clearBlockSelection();
    setState(() {
      _textScale = (_textScale + _textScaleStep).clamp(
        _minTextScale,
        _maxTextScale,
      );
    });
  }

  void _decreaseTextScale() {
    _clearBlockSelection();
    setState(() {
      _textScale = (_textScale - _textScaleStep).clamp(
        _minTextScale,
        _maxTextScale,
      );
    });
  }

  void _resetTextScale() {
    _clearBlockSelection();
    setState(() {
      _textScale = 1.0;
    });
    AppToast.info(context, AppLocalizations.of(context).toastTextSizeReset);
  }

  int _estimateReadingMinutes(Lesson lesson) {
    var wordCount = 0;
    for (final block in lesson.blocks) {
      final text = switch (block) {
        HeadingBlock(:final text) => text,
        ParagraphBlock(:final text) => text,
        ScriptureBlock(:final text, :final reference) => '$text $reference',
        PrayerBlock(:final title, :final text) => '$title $text',
        CalloutBlock(:final title, :final text) => '${title ?? ''} $text',
      };
      final parts = text.trim().split(RegExp(r'\s+'));
      if (parts.isNotEmpty && parts.first.isNotEmpty) {
        wordCount += parts.length;
      }
    }
    return (wordCount / 180).ceil().clamp(1, 45);
  }

  void _openFullImageViewer(String imagePath) {
    final isAmharic = LanguageController.instance.isAmharic;
    if (imagePath.isEmpty) {
      AppToast.info(
        context,
        isAmharic
            ? 'ለዚህ ትምህርት ስዕል የለም።'
            : 'No artwork is available for this lesson.',
      );
      return;
    }
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      barrierColor: cs.scrim.withValues(alpha: 0.92),
      builder: (dialogContext) {
        final dialogScheme = Theme.of(dialogContext).colorScheme;
        return Dialog.fullscreen(
          backgroundColor: dialogScheme.scrim,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: ArtworkDim(
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.image_not_supported_outlined,
                          color: dialogScheme.onSurfaceVariant,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 12,
                child: SafeArea(
                  child: _GlassControlButton(
                    tooltip: isAmharic ? 'ዝጋ' : 'Close',
                    onTap: () => Navigator.of(dialogContext).pop(),
                    child: Icon(
                      Icons.close_rounded,
                      color: dialogScheme.onSurface,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareLesson(Lesson? lesson) async {
    final l10n = AppLocalizations.of(context);
    try {
      final title = lesson?.title ?? widget.lessonItem.text;
      final firstParagraph =
          lesson?.blocks
              .whereType<ParagraphBlock>()
              .map((block) => block.text.trim())
              .firstWhere((text) => text.isNotEmpty, orElse: () => '') ??
          '';
      final verse =
          lesson?.blocks
              .whereType<ScriptureBlock>()
              .map((block) => block.reference.trim())
              .firstWhere((text) => text.isNotEmpty, orElse: () => '') ??
          '';
      final buffer = StringBuffer(title);
      if (firstParagraph.isNotEmpty) buffer.write('\n\n$firstParagraph');
      if (verse.isNotEmpty) buffer.write('\n\n$verse');
      await Share.share(buffer.toString());
    } catch (_) {
      if (!mounted) return;
      AppToast.error(context, l10n.blockShareFailed);
    }
  }

  Future<void> _addNote() => _openNotesSheet(startNew: true);

  Future<void> _showActionsMenu(Lesson? lesson, String imagePath) async {
    final isAmharic = LanguageController.instance.isAmharic;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.of(context).containerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final sheetTheme = Theme.of(sheetContext);
        final scheme = sheetTheme.colorScheme;

        Widget actionTile({
          required IconData icon,
          required String label,
          required String subtitle,
          required VoidCallback onTap,
        }) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: scheme.outline),
              ),
              tileColor: scheme.surface,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: scheme.primary, size: 20),
              ),
              title: Text(
                label,
                style: sheetTheme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                subtitle,
                style: sheetTheme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                onTap();
              },
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
                child: Text(
                  isAmharic ? 'የንባብ ቁጥጥሮች' : 'Reading controls',
                  style: sheetTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              actionTile(
                icon: Icons.fullscreen_rounded,
                label: isAmharic ? 'ሙሉ ስዕል ይመልከቱ' : 'View full artwork',
                subtitle: isAmharic
                    ? 'ስዕሉን በሙሉ መጠን ይመልከቱ'
                    : 'Open the artwork at full size',
                onTap: () => _openFullImageViewer(imagePath),
              ),
              actionTile(
                icon: Icons.share_rounded,
                label: isAmharic ? 'ትምህርቱን አጋራ' : 'Share lesson',
                subtitle: isAmharic
                    ? 'ትምህርቱን ከሌሎች ጋር ያጋሩ'
                    : 'Send this lesson to others',
                onTap: () => _shareLesson(lesson),
              ),
              actionTile(
                icon: Icons.edit_note_rounded,
                label: isAmharic ? 'ማስታወሻ ያክሉ' : 'Add note',
                subtitle: isAmharic
                    ? 'የግል ማስታወሻ ያስቀምጡ'
                    : 'Save a personal reflection',
                onTap: _addNote,
              ),
              actionTile(
                icon: Icons.format_size_rounded,
                label: isAmharic ? 'የፊደል መጠን መደበኛ አድርግ' : 'Reset text size',
                subtitle: isAmharic
                    ? 'ወደ መደበኛ የንባብ መጠን ይመለሱ'
                    : 'Return to the default reading size',
                onTap: _resetTextScale,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFallbackHeroBackground(ColorScheme cs, bool isDark) {
    final Color startColor = isDark
        ? Color.alphaBlend(cs.primary.withValues(alpha: 0.30), cs.surface)
        : cs.primary;
    final Color endColor = isDark
        ? Color.alphaBlend(
            cs.primary.withValues(alpha: 0.14),
            cs.surfaceContainerHighest,
          )
        : Color.alphaBlend(cs.scrim.withValues(alpha: 0.34), cs.primary);
    final Color ornamentColor = isDark ? cs.primary : cs.onPrimary;
    final Color accentRingColor = cs.secondary;

    Widget ornament(double size, {Color? fill, Color? ring}) =>
        ExcludeSemantics(
          child: IgnorePointer(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: ring == null
                    ? null
                    : Border.all(color: ring, width: 1.2),
              ),
            ),
          ),
        );

    return DecoratedBox(
      key: const ValueKey('lesson-hero-fallback'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -42,
            top: -36,
            child: ornament(190, fill: ornamentColor.withValues(alpha: 0.10)),
          ),
          Positioned(
            right: 14,
            top: 4,
            child: ornament(130, ring: accentRingColor.withValues(alpha: 0.28)),
          ),
          Positioned(
            left: -48,
            bottom: 18,
            child: ornament(150, fill: ornamentColor.withValues(alpha: 0.06)),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(
    String titleText,
    String imagePath,
    String categoryLabel,
    ColorScheme cs,
    bool isDark,
    bool isAmharic,
    double heroOpacity,
  ) {
    final theme = Theme.of(context);
    final ac = context.app;
    final hasImage = imagePath.isNotEmpty && _failedImagePath != imagePath;
    final trimmedCategory = categoryLabel.trim();

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasImage)
          GestureDetector(
            onTap: () => _openFullImageViewer(imagePath),
            child: ArtworkDim(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, _, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _failedImagePath != imagePath) {
                      setState(() => _failedImagePath = imagePath);
                    }
                  });
                  return _buildFallbackHeroBackground(cs, isDark);
                },
              ),
            ),
          )
        else
          _buildFallbackHeroBackground(cs, isDark),
        if (hasImage)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: ac.heroFadeGradient),
              ),
            ),
          ),
        // Soft translucent cloud/mist blend where the artwork meets the
        // reading area. Kept low so it never washes over the title/subtitle.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: hasImage ? 150 : 64,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: hasImage
                      ? [
                          ac.background.withValues(alpha: 0.0),
                          ac.background.withValues(alpha: 0.0),
                          ac.background.withValues(alpha: 0.42),
                          ac.background.withValues(alpha: 0.88),
                        ]
                      : [
                          ac.background.withValues(alpha: 0.0),
                          ac.background.withValues(alpha: 0.25),
                          ac.background.withValues(alpha: 0.72),
                        ],
                  stops: hasImage
                      ? const [0.0, 0.52, 0.82, 1.0]
                      : const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
        ),
        // Feathered glow that keeps the transition airy rather than a hard cutoff.
        Positioned(
          left: -40,
          right: -40,
          bottom: -46,
          height: hasImage ? 140 : 88,
          child: IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.bottomCenter,
                    radius: 1.0,
                    colors: [
                      ac.background.withValues(alpha: 0.45),
                      ac.background.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 40,
          child: IgnorePointer(
            ignoring: heroOpacity < 0.05,
            child: Opacity(
              opacity: heroOpacity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (trimmedCategory.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ac.goldDecorative.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: ac.goldDecorative.withValues(alpha: 0.45),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        trimmedCategory.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: ac.onImage,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    titleText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: ac.onImage,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                      shadows: [
                        Shadow(
                          color: ac.scrimColor.withValues(alpha: 0.55),
                          blurRadius: 10,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: 15,
                        color: ac.onImageMuted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isAmharic
                              ? 'የካቶሊክ እምነትና ማሰላሰል'
                              : 'Catholic Doctrine & Reflection',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ac.onImageMuted,
                            fontStyle: isAmharic
                                ? FontStyle.normal
                                : FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar(
    Lesson? lesson,
    String titleText,
    String imagePath,
    String categoryLabel,
    double expandedHeight,
    ColorScheme cs,
    Color pageBackgroundColor,
    bool isDark,
    bool isAmharic,
  ) {
    final theme = Theme.of(context);
    return SliverAppBar(
      expandedHeight: expandedHeight,
      toolbarHeight: kToolbarHeight,
      pinned: true,
      stretch: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: pageBackgroundColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leadingWidth: 62,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: _GlassControlButton(
            tooltip: isAmharic ? 'ተመለስ' : 'Back',
            onTap: () => Navigator.maybePop(context),
            child: Icon(
              Icons.arrow_back_rounded,
              color: cs.onSurface,
              size: 20,
            ),
          ),
        ),
      ),
      titleSpacing: 6,
      title: ValueListenableBuilder<double>(
        valueListenable: _collapseProgress,
        builder: (context, progress, child) {
          final double titleOpacity = ((progress - 0.78) / 0.22).clamp(
            0.0,
            1.0,
          );
          return AnimatedOpacity(
            opacity: titleOpacity,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: IgnorePointer(ignoring: titleOpacity < 0.05, child: child),
          );
        },
        child: Text(
          titleText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: cs.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      actions: [
        Center(
          child: _GlassScalePill(
            decreaseTooltip: isAmharic ? 'ፊደል ቀንስ' : 'Decrease text size',
            increaseTooltip: isAmharic ? 'ፊደል ጨምር' : 'Increase text size',
            onDecrease: _decreaseTextScale,
            onIncrease: _increaseTextScale,
          ),
        ),
        const SizedBox(width: 6),
        Center(
          child: _GlassControlButton(
            tooltip: isAmharic ? 'ተጨማሪ አማራጮች' : 'More options',
            onTap: () => _showActionsMenu(lesson, imagePath),
            child: Icon(Icons.more_vert_rounded, color: cs.onSurface, size: 20),
          ),
        ),
        const SizedBox(width: 12),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final settings = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
          final double collapseRatio =
              settings != null && settings.maxExtent > settings.minExtent
              ? ((settings.maxExtent - settings.currentExtent) /
                        (settings.maxExtent - settings.minExtent))
                    .clamp(0.0, 1.0)
              : 0.0;
          final double heroOpacity = (1.0 - ((collapseRatio - 0.30) / 0.42))
              .clamp(0.0, 1.0);

          return FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: _buildHero(
              titleText,
              imagePath,
              categoryLabel,
              cs,
              isDark,
              isAmharic,
              heroOpacity,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheetHeaderBand(
    Lesson lesson,
    String categoryLabel,
    ColorScheme cs,
    ThemeData theme,
    bool isDark,
    bool isAmharic,
  ) {
    final readMinutes = _estimateReadingMinutes(lesson);
    final l10n = AppLocalizations.of(context);
    final ac = context.app;
    final displayCategory = categoryLabel.trim().isNotEmpty
        ? categoryLabel
        : (isAmharic ? 'ትምህርት' : 'Lesson');

    return Container(
      width: double.infinity,
      // Extra top padding clears the tucked sheet overlap so pills never clip.
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 18),
      color: ac.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // All three pills share a single evenly spaced row; labels ellipsize
          // instead of wrapping so nothing is clipped top or bottom.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _MetaPill(
                  icon: Icons.auto_stories_rounded,
                  label: displayCategory,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetaPill(
                  icon: Icons.schedule_rounded,
                  label: isAmharic
                      ? '$readMinutes ደቂቃ ንባብ'
                      : '$readMinutes min read',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetaPill(
                  key: const ValueKey('lesson-notes-chip'),
                  icon: Icons.sticky_note_2_rounded,
                  label: l10n.notesTab,
                  count: _lessonNoteCount,
                  onTap: _openNotesSheet,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const GildedDivider(),
        ],
      ),
    );
  }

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
        final pageBackgroundColor = ac.background;
        final sheetSurfaceColor = ac.background;

        return Scaffold(
          backgroundColor: pageBackgroundColor,
          body: FutureBuilder<Lesson?>(
            future: _lessonFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final expandedHeight = (MediaQuery.sizeOf(context).height * 0.42)
                  .clamp(290.0, 390.0);
              _collapseExtent = (expandedHeight - kToolbarHeight).clamp(
                1.0,
                expandedHeight,
              );

              final lesson = snapshot.hasError ? null : snapshot.data;

              if (lesson == null) {
                final fallbackTitle = localized(
                  widget.lessonItem.text,
                  widget.lessonItem.titleAm,
                );
                final fallbackCategory = localized(
                  widget.lessonItem.category,
                  widget.lessonItem.categoryAm,
                );
                return CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    _buildAppBar(
                      null,
                      fallbackTitle,
                      widget.lessonItem.imagePath,
                      fallbackCategory,
                      expandedHeight,
                      cs,
                      pageBackgroundColor,
                      isDark,
                      isAmharic,
                    ),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 56,
                                color: cs.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isAmharic
                                    ? 'ይዘቱ በቅርቡ ይመጣል'
                                    : 'Content Coming Soon',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isAmharic
                                    ? 'ይህ ትምህርት አሁን ለዲጂታል ቤተ-መጻሕቱ እየተዘጋጀ ነው።'
                                    : 'This lesson is currently being formatted for the digital library.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final lessonTitle = localized(lesson.title, lesson.titleAm);
              final imagePath = widget.lessonItem.imagePath.isNotEmpty
                  ? widget.lessonItem.imagePath
                  : (lesson.imagePath ?? '');
              final categoryLabel = lesson.category.isNotEmpty
                  ? localized(lesson.category, lesson.categoryAm)
                  : localized(
                      widget.lessonItem.category,
                      widget.lessonItem.categoryAm,
                    );
              final l10n = AppLocalizations.of(context);
              final noteCounts = <int, int>{};
              for (final note in LessonNoteRepository.instance.notes) {
                final blockIndex = note.blockIndex;
                if (note.lessonId != _lessonId || blockIndex == null) continue;
                noteCounts.update(
                  blockIndex,
                  (count) => count + 1,
                  ifAbsent: () => 1,
                );
              }

              final initialBlockIndex = widget.initialBlockIndex;
              if (!_didAutoScroll && initialBlockIndex != null) {
                _didAutoScroll = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _scrollToBlock(initialBlockIndex, pulse: true);
                });
              }

              final selectedIndex = _selectedBlockIndex;
              final selectedBlock =
                  selectedIndex != null &&
                      selectedIndex >= 0 &&
                      selectedIndex < lesson.blocks.length
                  ? lesson.blocks[selectedIndex]
                  : null;

              final content = CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildAppBar(
                    lesson,
                    lessonTitle,
                    imagePath,
                    categoryLabel,
                    expandedHeight,
                    cs,
                    pageBackgroundColor,
                    isDark,
                    isAmharic,
                  ),
                  SliverToBoxAdapter(
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Container(
                        decoration: BoxDecoration(color: sheetSurfaceColor),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSheetHeaderBand(
                              lesson,
                              categoryLabel,
                              cs,
                              theme,
                              isDark,
                              isAmharic,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Divider(
                                    thickness: 0.8,
                                    color: cs.outlineVariant.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TweenAnimationBuilder<double>(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOut,
                                    tween: Tween<double>(
                                      begin: _textScale,
                                      end: _textScale,
                                    ),
                                    builder: (context, scale, child) {
                                      return MediaQuery(
                                        data: MediaQuery.of(context).copyWith(
                                          textScaler: TextScaler.linear(scale),
                                        ),
                                        child: child ?? const SizedBox.shrink(),
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: List.generate(
                                        lesson.blocks.length,
                                        (index) {
                                          final block = lesson.blocks[index];
                                          return KeyedSubtree(
                                            key: _blockKeys.putIfAbsent(
                                              index,
                                              () => GlobalKey(),
                                            ),
                                            child: LessonBlockWidget(
                                              block: block,
                                              selected:
                                                  _selectedBlockIndex == index,
                                              pulse: _pulseBlockIndex == index,
                                              noteCount: noteCounts[index] ?? 0,
                                              noteTooltip:
                                                  l10n.blockNoteIndicator,
                                              onTap: () => _selectBlock(index),
                                              onNoteTap: () =>
                                                  _openBlockNotes(index, block),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 36),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 1,
                                        color: ac.goldDecorative.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Icon(
                                          Icons.auto_awesome,
                                          size: 18,
                                          color: ac.goldDecorative,
                                        ),
                                      ),
                                      Container(
                                        width: 44,
                                        height: 1,
                                        color: ac.goldDecorative.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Center(
                                    child: Text(
                                      'AMEN',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            letterSpacing: 3.0,
                                            fontWeight: FontWeight.bold,
                                            color: ac.goldReadable,
                                          ),
                                    ),
                                  ),
                                  SizedBox(
                                    height:
                                        MediaQuery.paddingOf(context).bottom +
                                        12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _clearBlockSelection,
                    child: content,
                  ),
                  if (_selectedBlockIndex != null &&
                      _actionBarTop != null &&
                      selectedBlock != null)
                    Positioned(
                      top: _actionBarTop!,
                      left: 16,
                      right: 16,
                      child: Center(
                        child: _BlockActionBar(
                          onNote: () => _openNewBlockNote(
                            _selectedBlockIndex!,
                            selectedBlock,
                          ),
                          onCopy: () => _copyBlock(selectedBlock),
                          onShare: () => _shareBlock(selectedBlock),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _BlockActionBar extends StatelessWidget {
  const _BlockActionBar({
    required this.onNote,
    required this.onCopy,
    required this.onShare,
  });

  final VoidCallback onNote;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);

    Widget action({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Material(
      key: const ValueKey('block-action-bar'),
      elevation: 8,
      color: colors.containerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.goldDecorative.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            action(
              icon: Icons.edit_note_rounded,
              label: l10n.blockActionNote,
              onTap: onNote,
            ),
            Container(
              width: 1,
              height: 20,
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
            action(
              icon: Icons.copy_rounded,
              label: l10n.blockActionCopy,
              onTap: onCopy,
            ),
            action(
              icon: Icons.ios_share_rounded,
              label: l10n.blockActionShare,
              onTap: onShare,
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassControlButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String? tooltip;

  const _GlassControlButton({
    required this.child,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final button = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 9.0, sigmaY: 9.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: isDark ? 0.66 : 0.72),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: cs.onSurface.withValues(alpha: 0.28),
                  width: 1.0,
                ),
              ),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _GlassScalePill extends StatelessWidget {
  final String decreaseTooltip;
  final String increaseTooltip;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _GlassScalePill({
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 9.0, sigmaY: 9.0),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: isDark ? 0.66 : 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.onSurface.withValues(alpha: 0.28),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: decreaseTooltip,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onDecrease,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 40,
                      child: Center(
                        child: Text(
                          'A-',
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 20,
                color: cs.onSurface.withValues(alpha: 0.22),
              ),
              Tooltip(
                message: increaseTooltip,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onIncrease,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 40,
                      child: Center(
                        child: Text(
                          'A+',
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Neutral meta pill used in the sheet header (category / reading time / note).
/// Sizes to its content with vertical padding so labels never clip or squish.
class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback? onTap;

  const _MetaPill({
    super.key,
    required this.icon,
    required this.label,
    this.count = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final ac = context.app;

    return Material(
      color: cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(color: cs.outlineVariant, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  key: const ValueKey('lesson-notes-chip-count'),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ac.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: tt.labelSmall?.copyWith(
                      color: ac.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
