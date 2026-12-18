import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/prayer_data.dart';
import 'package:operation_001/prayer_model.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/theme_tokens.dart';
import 'package:operation_001/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

class NovenaPrayerDetailScreen extends StatefulWidget {
  const NovenaPrayerDetailScreen({super.key, required this.prayer});

  final NovenaCombo prayer;

  @override
  State<NovenaPrayerDetailScreen> createState() =>
      _NovenaPrayerDetailScreenState();
}

class _NovenaPrayerDetailScreenState extends State<NovenaPrayerDetailScreen> {
  int? _focusedStepIndex;
  double _fontSizeOffset = 0.0;

  late final List<PrayerStep> _steps = _resolveSteps();
  late final String _image = _resolveImage();

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _collapseProgress = ValueNotifier<double>(0.0);
  double _collapseExtent = 260.0;

  List<PrayerStep> _resolveSteps() {
    return PrayerData.getPrayer(widget.prayer.text);
  }

  String _resolveImage() {
    final path = widget.prayer.imagePath;
    final isPlaceholder =
        path.isEmpty || path.contains('sunrise') || path.contains('rosary');
    return isPlaceholder ? PrayerData.getImagePath(widget.prayer.text) : path;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateCollapseProgress);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateCollapseProgress);
    _scrollController.dispose();
    _collapseProgress.dispose();
    super.dispose();
  }

  void _updateCollapseProgress() {
    if (!mounted || !_scrollController.hasClients) return;
    final ratio = (_scrollController.offset / _collapseExtent).clamp(0.0, 1.0);
    if ((ratio - _collapseProgress.value).abs() > 0.002) {
      _collapseProgress.value = ratio;
    }
  }

  void _onTapStep(int index) {
    setState(() {
      _focusedStepIndex = _focusedStepIndex == index ? null : index;
    });
  }

  void _zoomIn() {
    setState(() {
      if (_fontSizeOffset < 8.0) _fontSizeOffset += 2.0;
    });
  }

  void _zoomOut() {
    setState(() {
      if (_fontSizeOffset > -4.0) _fontSizeOffset -= 2.0;
    });
  }

  void _resetZoom() {
    setState(() {
      _fontSizeOffset = 0.0;
    });
  }

  void _sharePrayer(String title, String langCode) {
    final buffer = StringBuffer();
    buffer.writeln('🕊️ $title\n');
    for (var step in _steps) {
      if (step.sectionHeader != null && step.sectionHeader!.isNotEmpty) {
        buffer.writeln('--- ${step.sectionHeader} ---');
      }
      buffer.writeln(step.getContent(langCode));
      buffer.writeln();
    }
    buffer.writeln('Shared via Ethiopian Catholic Devotional App');
    Share.share(buffer.toString());
  }

  void _copyPrayerText(String langCode) {
    final buffer = StringBuffer();
    for (var step in _steps) {
      buffer.writeln(step.getContent(langCode));
      buffer.writeln();
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    final l10n = AppLocalizations.of(context);
    AppToast.success(context, l10n.prayerTextCopied);
  }

  Future<void> _showActionsMenu(String langCode, bool isAmharic) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: context.app.containerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.sheet),
        ),
      ),
      builder: (sheetContext) {
        final sheetCs = sheetContext.cs;
        final tt = sheetContext.tt;

        Widget actionTile({
          required IconData icon,
          required String label,
          required VoidCallback onTap,
        }) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                side: BorderSide(color: sheetCs.outlineVariant),
              ),
              tileColor: sheetCs.surfaceContainerLow,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: sheetCs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: sheetCs.primary, size: 20),
              ),
              title: Text(
                label,
                style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: sheetCs.onSurfaceVariant,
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
                    color: sheetCs.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              actionTile(
                icon: Icons.copy_rounded,
                label: isAmharic ? 'ጽሑፍ ቅዳ' : 'Copy Prayer Text',
                onTap: () => _copyPrayerText(langCode),
              ),
              actionTile(
                icon: Icons.format_size_rounded,
                label: isAmharic ? 'የፊደል መጠን መደበኛ አድርግ' : 'Reset Text Size',
                onTap: _resetZoom,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = context.cs;
    final ac = context.app;
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, child) {
        final isAmharic = LanguageController.instance.isAmharic;
        final String langCode = isAmharic ? 'am' : 'en';

        final String displayTitle = PrayerData.getMainTitle(
          widget.prayer.text,
          langCode,
        );

        final expandedHeight = (MediaQuery.sizeOf(context).height * 0.42).clamp(
          290.0,
          390.0,
        );
        _collapseExtent = (expandedHeight - kToolbarHeight).clamp(
          1.0,
          expandedHeight,
        );

        return Scaffold(
          backgroundColor: ac.background,
          body: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(
                cs,
                displayTitle,
                langCode,
                isAmharic,
                expandedHeight,
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: BoxDecoration(color: ac.background),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderBand(cs, ac),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_steps.isEmpty)
                                _buildEmptyState(cs, isAmharic)
                              else
                                for (int i = 0; i < _steps.length; i++) ...[
                                  _PrayerStepItem(
                                    index: i,
                                    stepData: _steps[i],
                                    langCode: langCode,
                                    isAmharic: isAmharic,
                                    fontSizeOffset: _fontSizeOffset,
                                    isFocused: _focusedStepIndex == i,
                                    isDimmed:
                                        _focusedStepIndex != null &&
                                        _focusedStepIndex != i,
                                    isDark: isDark,
                                    marianAccent: cs.primary,
                                    goldAccent: cs.secondary,
                                    textColor: cs.onSurface,
                                    onTap: () => _onTapStep(i),
                                  ),
                                  if (i < _steps.length - 1)
                                    const SizedBox(height: 18),
                                ],
                              const SizedBox(height: 36),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 50,
                                    height: 0.5,
                                    color: cs.primary.withValues(alpha: 0.4),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '✦',
                                      style: TextStyle(
                                        color: cs.secondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 50,
                                    height: 0.5,
                                    color: cs.primary.withValues(alpha: 0.4),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: Text(
                                  'Deo Gratias',
                                  style: context.tt.labelMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.paddingOf(context).bottom + 12,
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
          ),
        );
      },
    );
  }

  Widget _buildHeaderBand(ColorScheme cs, AppColors ac) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      color: ac.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 0.5,
                  color: cs.primary.withValues(alpha: 0.4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: CustomPaint(
                  size: const Size(10, 10),
                  painter: _CrossOrnamentPainter(color: cs.primary),
                ),
              ),
              Expanded(
                child: Container(
                  height: 0.5,
                  color: cs.primary.withValues(alpha: 0.4),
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

  Widget _buildEmptyState(ColorScheme cs, bool isAmharic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Text(
        isAmharic
            ? 'የዚህ ጸሎት ጽሑፍ በቅርቡ ይታከላል።'
            : 'The text for this prayer is being added soon.',
        textAlign: TextAlign.center,
        style: isAmharic
            ? AppTheme.amharicBody(
                context,
                fontSize: 16 + _fontSizeOffset,
              ).copyWith(
                color: cs.onSurface.withValues(alpha: 0.75),
                fontStyle: FontStyle.italic,
              )
            : TextStyle(
                fontFamily: 'Georgia',
                fontStyle: FontStyle.italic,
                color: cs.onSurface.withValues(alpha: 0.7),
                fontSize: 16 + _fontSizeOffset,
              ),
      ),
    );
  }

  Widget _buildHero(ColorScheme cs, String displayTitle, double heroOpacity) {
    final tt = context.tt;
    final ac = context.app;
    final String category = widget.prayer.category.trim();
    final String badge = category.isNotEmpty
        ? category.toUpperCase()
        : 'PRAYER';

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_image.isNotEmpty)
          ArtworkDim(
            child: Image.asset(
              _image,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => Container(color: ac.containerHigh),
            ),
          )
        else
          Container(color: ac.containerHigh),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: ac.heroFadeGradient),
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
                      badge,
                      style: tt.labelSmall?.copyWith(
                        color: ac.onImage,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.headlineMedium?.copyWith(
                      color: ac.onImage,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                      shadows: [
                        Shadow(
                          color: ac.scrimColor.withValues(alpha: 0.65),
                          blurRadius: 10,
                          offset: const Offset(0, 1),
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
  }

  Widget _buildAppBar(
    ColorScheme cs,
    String displayTitle,
    String langCode,
    bool isAmharic,
    double expandedHeight,
  ) {
    final theme = Theme.of(context);
    final ac = context.app;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      toolbarHeight: kToolbarHeight,
      pinned: true,
      stretch: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: ac.background,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leadingWidth: 62,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: _GlassControlButton(
            tooltip: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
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
          displayTitle,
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
            decreaseTooltip: 'Decrease Text Size',
            increaseTooltip: 'Increase Text Size',
            onDecrease: _zoomOut,
            onIncrease: _zoomIn,
          ),
        ),
        const SizedBox(width: 6),
        Center(
          child: _GlassControlButton(
            tooltip: 'Share Prayer',
            onTap: () => _sharePrayer(displayTitle, langCode),
            child: Icon(Icons.share_rounded, color: cs.onSurface, size: 20),
          ),
        ),
        const SizedBox(width: 6),
        Center(
          child: _GlassControlButton(
            tooltip: 'More options',
            onTap: () => _showActionsMenu(langCode, isAmharic),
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
            background: _buildHero(cs, displayTitle, heroOpacity),
          );
        },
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

class _PrayerStepItem extends StatelessWidget {
  const _PrayerStepItem({
    required this.index,
    required this.stepData,
    required this.langCode,
    required this.isAmharic,
    required this.fontSizeOffset,
    required this.isFocused,
    required this.isDimmed,
    required this.isDark,
    required this.marianAccent,
    required this.goldAccent,
    required this.textColor,
    required this.onTap,
  });

  final int index;
  final PrayerStep stepData;
  final String langCode;
  final bool isAmharic;
  final double fontSizeOffset;
  final bool isFocused;
  final bool isDimmed;
  final bool isDark;
  final Color marianAccent;
  final Color goldAccent;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final contentText = stepData.getContent(langCode);

    final String? rawHeader = isAmharic
        ? ((stepData.sectionHeaderAm != null &&
                  stepData.sectionHeaderAm!.isNotEmpty)
              ? stepData.sectionHeaderAm
              : stepData.sectionHeader)
        : stepData.sectionHeader;

    final bool hasHeader = rawHeader != null && rawHeader.trim().isNotEmpty;
    final String header = hasHeader ? rawHeader.trim() : '';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: isDimmed ? 0.38 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isFocused
                ? marianAccent.withValues(alpha: isDark ? 0.18 : 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isFocused
                  ? marianAccent.withValues(alpha: 0.4)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasHeader && header.toLowerCase() != 'reading focus') ...[
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 1,
                      color: marianAccent.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      header.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: marianAccent,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              index == 0
                  ? _DropCapBody(
                      text: contentText,
                      textColor: textColor,
                      dropColor: marianAccent,
                      fontSizeOffset: fontSizeOffset,
                      isAmharic: isAmharic,
                    )
                  : _StandardBody(
                      text: contentText,
                      textColor: textColor,
                      fontSizeOffset: fontSizeOffset,
                      isAmharic: isAmharic,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropCapBody extends StatelessWidget {
  const _DropCapBody({
    required this.text,
    required this.textColor,
    required this.dropColor,
    required this.fontSizeOffset,
    required this.isAmharic,
  });

  final String text;
  final Color textColor;
  final Color dropColor;
  final double fontSizeOffset;
  final bool isAmharic;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    final dropLetter = text[0];
    final remainder = text.substring(1);

    final TextStyle dropStyle = isAmharic
        ? AppTheme.amharicBody(
            context,
            fontSize: 46 + fontSizeOffset,
          ).copyWith(fontWeight: FontWeight.bold, color: dropColor, height: 1.0)
        : TextStyle(
            fontFamily: 'Georgia',
            fontSize: 46 + fontSizeOffset,
            fontWeight: FontWeight.bold,
            color: dropColor,
            height: 1.0,
          );

    final TextStyle bodyStyle = isAmharic
        ? AppTheme.amharicBody(
            context,
            fontSize: 16.5 + fontSizeOffset,
          ).copyWith(color: textColor)
        : TextStyle(
            fontFamily: 'Georgia',
            fontSize: 16.5 + fontSizeOffset,
            color: textColor,
            height: 1.65,
            letterSpacing: 0.15,
          );

    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Text(dropLetter, style: dropStyle),
            ),
          ),
          TextSpan(text: remainder, style: bodyStyle),
        ],
      ),
      textAlign: TextAlign.left,
    );
  }
}

class _StandardBody extends StatelessWidget {
  const _StandardBody({
    required this.text,
    required this.textColor,
    required this.fontSizeOffset,
    required this.isAmharic,
  });

  final String text;
  final Color textColor;
  final double fontSizeOffset;
  final bool isAmharic;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = isAmharic
        ? AppTheme.amharicBody(
            context,
            fontSize: 16.5 + fontSizeOffset,
          ).copyWith(color: textColor)
        : TextStyle(
            fontFamily: 'Georgia',
            fontSize: 16.5 + fontSizeOffset,
            color: textColor,
            height: 1.65,
            letterSpacing: 0.15,
          );

    return Text(text, style: style);
  }
}

class _CrossOrnamentPainter extends CustomPainter {
  _CrossOrnamentPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.35),
      Offset(size.width, size.height * 0.35),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CrossOrnamentPainter oldDelegate) =>
      oldDelegate.color != color;
}
