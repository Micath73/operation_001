import 'package:flutter/material.dart';
import 'package:operation_001/theme_tokens.dart';

/// An open book (two-page spread) card widget featuring a left page framed image
/// and a right page text layout with category label, 14sp serif title (up to 3 lines),
/// and a gold cross mark ornament.
class OpenBookSpreadCard extends StatelessWidget {
  final Widget image;
  final String categoryLabel;
  final String title;
  final VoidCallback? onTap;
  final bool isAmharic;
  final List<String>? ethiopicFallbacks;

  const OpenBookSpreadCard({
    super.key,
    required this.image,
    required this.categoryLabel,
    required this.title,
    this.onTap,
    this.isAmharic = false,
    this.ethiopicFallbacks,
  });

  @override
  Widget build(BuildContext context) {
    final goldColor = context.app.goldDecorative;

    // Parchment tones:
    // Main page fill: surface blended with 8% gold
    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.08),
      context.cs.surface,
    );
    // Page edges fill: surface blended with 16% gold
    final pageEdgesBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.16),
      context.cs.surface,
    );

    const spreadRadius = BorderRadius.all(Radius.circular(8));

    return SizedBox(
      width: 232,
      height: 144,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. PAGE EDGES (behind bottom of spread)
          // Inset 5px from each side (width = 222), 10px tall, sticking out 4px below spread
          Positioned(
            left: 5,
            top: 130,
            width: 222,
            height: 10,
            child: Container(
              decoration: BoxDecoration(
                color: pageEdgesBg,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                border: Border.all(
                  color: goldColor.withValues(alpha: 0.5),
                  width: 1.0,
                ),
              ),
            ),
          ),

          // 2. OPEN BOOK SPREAD (232 wide x 140 tall)
          Positioned(
            left: 0,
            top: 0,
            width: 232,
            height: 140,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: spreadRadius,
                onTap: onTap,
                child: Container(
                  width: 232,
                  height: 140,
                  decoration: BoxDecoration(
                    color: parchmentBg,
                    borderRadius: spreadRadius,
                    border: Border.all(color: goldColor, width: 1.0),
                  ),
                  child: Stack(
                    children: [
                      // SPREAD CONTENT: LEFT PAGE + GUTTER + RIGHT PAGE
                      Row(
                        children: [
                          // --- LEFT PAGE (111 wide) ---
                          SizedBox(
                            width: 111,
                            height: 140,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                12.0,
                                12.0,
                                10.0,
                                12.0,
                              ),
                              child: Container(
                                width: double.infinity,
                                height: double.infinity,
                                padding: const EdgeInsets.all(2.0),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: goldColor,
                                    width: 1.0,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: image,
                                ),
                              ),
                            ),
                          ),

                          // --- SEAM / GUTTER (10px wide) ---
                          Container(
                            width: 10,
                            height: 140,
                            color: goldColor.withValues(alpha: 0.22),
                          ),

                          // --- RIGHT PAGE (111 wide) ---
                          SizedBox(
                            width: 111,
                            height: 140,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10.0,
                                14.0,
                                10.0,
                                8.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Category label
                                  Text(
                                    categoryLabel,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: goldColor,
                                      fontFamilyFallback: isAmharic
                                          ? ethiopicFallbacks
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  // Lesson title (14sp serif, line height 1.35, maxLines 3)
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        title,
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            (context.tt.bodyMedium ??
                                                    const TextStyle())
                                                .copyWith(
                                                  fontSize: 14,
                                                  height: 1.35,
                                                  fontWeight: FontWeight.w600,
                                                  color: context.cs.onSurface,
                                                  fontFamilyFallback: isAmharic
                                                      ? ethiopicFallbacks
                                                      : null,
                                                ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  // Gold cross mark ornament at bottom center
                                  Icon(
                                    Icons.add,
                                    size: 12,
                                    color: goldColor.withValues(alpha: 0.8),
                                  ),
                                ],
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
          ),
        ],
      ),
    );
  }
}
