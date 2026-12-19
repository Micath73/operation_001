import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:operation_001/theme_tokens.dart';

class FolioCardSpec {
  FolioCardSpec._();

  static const double sheetWidth = 136.0;
  static const double sheetHeight = 176.0;
  static const double borderWidth = 1.5;
  static const double sheetRadius = 4.0;

  static const double bandTopInset = 6.0;
  static const double bandSideInset = 8.0;
  static const double bandHeight = 9.0;
  static const double bandLineWidth = 1.0;
  static const double bandDiamondSize = 4.0;
  static const int bandDiamondCount = 6;

  static const double paintingTopGapBelowBand = 6.0;
  static const double paintingSideInset = 8.0;
  static const double paintingBottomInset = 8.0;
  static const double paintingWidth = 117.0; // 136 - 8*2 - 1.5*2 = 117
  static const double paintingHeight =
      143.0; // 176 - 6 - 9 - 6 - 8 - 1.5*2 = 144 ~ 143
  static const double paintingClipRadius = 2.0;
  static const double paintingBorderWidth = 1.0;

  static const double gapBelowSheet = 8.0;
  static const double categoryFontSize = 11.0;
  static const double categoryLineHeight = 1.3;
  static const double gapBelowCategory = 2.0;
  static const double titleFontSize = 12.0;
  static const double titleLineHeightEn = 1.3;
  static const double titleLineHeightAm = 1.5;

  static const double pressScale = 0.97;
  static const int pressDurationMs = 120;
  static const int imageFadeDurationMs = 200;

  static const double cardSpacing = 14.0;
  static const double rowHorizontalPadding = 15.0;
}

/// Calculates the overflow-proof height required for the Spiritual Lessons row.
double folioRowHeight(BuildContext context, {required bool isAmharic}) {
  final textScaler = MediaQuery.textScalerOf(context);
  final titleLineHeight = isAmharic
      ? FolioCardSpec.titleLineHeightAm
      : FolioCardSpec.titleLineHeightEn;

  final categoryHeight = textScaler.scale(
    FolioCardSpec.categoryFontSize * FolioCardSpec.categoryLineHeight,
  );
  final titleTwoLinesHeight =
      2 * textScaler.scale(FolioCardSpec.titleFontSize * titleLineHeight);

  return FolioCardSpec.sheetHeight +
      FolioCardSpec.gapBelowSheet +
      categoryHeight +
      FolioCardSpec.gapBelowCategory +
      titleTwoLinesHeight +
      18.0; // Generous slack to prevent any sub-pixel rounding overflow
}

/// A manuscript folio card widget representing a decorated parchment page
/// with a top gold diamond band and a gold-framed painting.
class FolioLessonCard extends StatefulWidget {
  final String title;
  final String category;
  final String? imagePath;
  final Widget? imageWidget;
  final VoidCallback? onTap;
  final bool isAmharic;
  final bool isOnline;
  final List<String>? ethiopicFallbacks;

  const FolioLessonCard({
    super.key,
    required this.title,
    required this.category,
    this.imagePath,
    this.imageWidget,
    this.onTap,
    this.isAmharic = false,
    this.isOnline = false,
    this.ethiopicFallbacks,
  });

  @override
  State<FolioLessonCard> createState() => _FolioLessonCardState();
}

class _FolioLessonCardState extends State<FolioLessonCard> {
  bool _isPressed = false;

  Widget _buildFallbackCross(Color goldColor) {
    return Container(
      color: Color.alphaBlend(
        goldColor.withValues(alpha: 0.08),
        Theme.of(context).colorScheme.surface,
      ),
      child: Center(child: Icon(Icons.add, size: 28, color: goldColor)),
    );
  }

  Widget _buildPainting(Color goldColor) {
    if (widget.imageWidget != null) {
      return widget.imageWidget!;
    }

    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
      final cacheWidth = (FolioCardSpec.paintingWidth * devicePixelRatio)
          .round();

      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            widget.imagePath!,
            fit: BoxFit.cover,
            cacheWidth: cacheWidth > 0 ? cacheWidth : null,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) {
                return AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(
                    milliseconds: FolioCardSpec.imageFadeDurationMs,
                  ),
                  child: child,
                );
              }
              return Container(
                color: Color.alphaBlend(
                  goldColor.withValues(alpha: 0.08),
                  Theme.of(context).colorScheme.surface,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) =>
                _buildFallbackCross(goldColor),
          ),
          if (widget.isOnline)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.88),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.open_in_new_rounded,
                  size: 12,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      );
    }

    return _buildFallbackCross(goldColor);
  }

  @override
  Widget build(BuildContext context) {
    final goldColor = context.app.goldDecorative;
    final theme = Theme.of(context);

    // Parchment fill: theme surface blended with gold at about 8%
    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.08),
      theme.colorScheme.surface,
    );

    const sheetRadius = BorderRadius.all(
      Radius.circular(FolioCardSpec.sheetRadius),
    );

    final titleLineHeight = widget.isAmharic
        ? FolioCardSpec.titleLineHeightAm
        : FolioCardSpec.titleLineHeightEn;

    final textScaler = MediaQuery.textScalerOf(context);
    final categoryHeight = textScaler.scale(
      FolioCardSpec.categoryFontSize * FolioCardSpec.categoryLineHeight,
    );
    final titleTwoLinesHeight =
        2 * textScaler.scale(FolioCardSpec.titleFontSize * titleLineHeight);
    final textBlockHeight =
        categoryHeight + FolioCardSpec.gapBelowCategory + titleTwoLinesHeight;

    return Semantics(
      button: true,
      label: "${widget.category}. ${widget.title}",
      child: SizedBox(
        width: FolioCardSpec.sheetWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. FOLIO SHEET
            AnimatedScale(
              scale: _isPressed ? FolioCardSpec.pressScale : 1.0,
              duration: const Duration(
                milliseconds: FolioCardSpec.pressDurationMs,
              ),
              child: SizedBox(
                width: FolioCardSpec.sheetWidth,
                height: FolioCardSpec.sheetHeight,
                child: Material(
                  color: parchmentBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: sheetRadius,
                    side: BorderSide(
                      color: goldColor,
                      width: FolioCardSpec.borderWidth,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: sheetRadius,
                    onTapDown: (_) => setState(() => _isPressed = true),
                    onTapUp: (_) => setState(() => _isPressed = false),
                    onTapCancel: () => setState(() => _isPressed = false),
                    onTap: widget.onTap,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: FolioCardSpec.bandSideInset,
                        right: FolioCardSpec.bandSideInset,
                        top: FolioCardSpec.bandTopInset,
                        bottom: FolioCardSpec.paintingBottomInset,
                      ),
                      child: Column(
                        children: [
                          // 2. DECORATIVE BAND ACROSS TOP
                          Container(
                            height: FolioCardSpec.bandHeight,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: goldColor,
                                  width: FolioCardSpec.bandLineWidth,
                                ),
                                bottom: BorderSide(
                                  color: goldColor,
                                  width: FolioCardSpec.bandLineWidth,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(
                                FolioCardSpec.bandDiamondCount,
                                (_) => Transform.rotate(
                                  angle: math.pi / 4,
                                  child: Container(
                                    width: FolioCardSpec.bandDiamondSize,
                                    height: FolioCardSpec.bandDiamondSize,
                                    color: goldColor,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: FolioCardSpec.paintingTopGapBelowBand,
                          ),

                          // 3. PAINTING WITH SINGLE 1PX GOLD BORDER DIRECTLY AROUND IT
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: goldColor,
                                  width: FolioCardSpec.paintingBorderWidth,
                                ),
                                borderRadius: BorderRadius.circular(
                                  FolioCardSpec.paintingClipRadius + 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  FolioCardSpec.paintingClipRadius,
                                ),
                                child: _buildPainting(goldColor),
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

            const SizedBox(height: FolioCardSpec.gapBelowSheet),

            // 4. BELOW THE SHEET: CATEGORY + TITLE
            SizedBox(
              height: textBlockHeight + 6.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.category,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: FolioCardSpec.categoryFontSize,
                      height: FolioCardSpec.categoryLineHeight,
                      fontWeight: FontWeight.w600,
                      color: goldColor,
                      fontFamilyFallback: widget.isAmharic
                          ? widget.ethiopicFallbacks
                          : null,
                    ),
                  ),
                  const SizedBox(height: FolioCardSpec.gapBelowCategory),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: (theme.textTheme.bodyMedium ?? const TextStyle())
                        .copyWith(
                          fontSize: FolioCardSpec.titleFontSize,
                          height: titleLineHeight,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          fontFamilyFallback: widget.isAmharic
                              ? widget.ethiopicFallbacks
                              : null,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static placeholder folio sheet shown while loading.
class FolioLoadingPlaceholderCard extends StatelessWidget {
  const FolioLoadingPlaceholderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final goldColor = context.app.goldDecorative;
    final theme = Theme.of(context);
    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.08),
      theme.colorScheme.surface,
    );

    return SizedBox(
      width: FolioCardSpec.sheetWidth,
      height: FolioCardSpec.sheetHeight,
      child: Material(
        color: parchmentBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FolioCardSpec.sheetRadius),
          side: BorderSide(
            color: goldColor.withValues(alpha: 0.5),
            width: FolioCardSpec.borderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: FolioCardSpec.bandSideInset,
            right: FolioCardSpec.bandSideInset,
            top: FolioCardSpec.bandTopInset,
            bottom: FolioCardSpec.paintingBottomInset,
          ),
          child: Column(
            children: [
              Container(
                height: FolioCardSpec.bandHeight,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: goldColor.withValues(alpha: 0.5),
                      width: FolioCardSpec.bandLineWidth,
                    ),
                    bottom: BorderSide(
                      color: goldColor.withValues(alpha: 0.5),
                      width: FolioCardSpec.bandLineWidth,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: FolioCardSpec.paintingTopGapBelowBand),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: goldColor.withValues(alpha: 0.08),
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.3),
                      width: FolioCardSpec.paintingBorderWidth,
                    ),
                    borderRadius: BorderRadius.circular(
                      FolioCardSpec.paintingClipRadius + 1,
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

/// Final folio sheet card displayed at the end of the lessons row to navigate to "See All".
class FolioSeeAllCard extends StatelessWidget {
  final VoidCallback onTap;
  final String seeAllText;

  const FolioSeeAllCard({
    super.key,
    required this.onTap,
    required this.seeAllText,
  });

  @override
  Widget build(BuildContext context) {
    final goldColor = context.app.goldDecorative;
    final theme = Theme.of(context);
    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.08),
      theme.colorScheme.surface,
    );

    return Semantics(
      button: true,
      label: seeAllText,
      child: SizedBox(
        width: FolioCardSpec.sheetWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: FolioCardSpec.sheetWidth,
              height: FolioCardSpec.sheetHeight,
              child: Material(
                color: parchmentBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    FolioCardSpec.sheetRadius,
                  ),
                  side: BorderSide(
                    color: goldColor,
                    width: FolioCardSpec.borderWidth,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(
                    FolioCardSpec.sheetRadius,
                  ),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(FolioCardSpec.bandSideInset),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 32, color: goldColor),
                        const SizedBox(height: 8),
                        Text(
                          seeAllText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: goldColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
