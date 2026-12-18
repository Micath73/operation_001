import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:operation_001/theme_tokens.dart';

/// A manuscript folio card widget representing a decorated parchment page
/// with top diamond band, gold hairline image frame, and reserved text block.
class ManuscriptFolioCard extends StatelessWidget {
  final Widget image;
  final String categoryLabel;
  final String title;
  final VoidCallback? onTap;
  final bool isAmharic;
  final List<String>? ethiopicFallbacks;

  const ManuscriptFolioCard({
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

    // Parchment fill: theme surface blended with gold at about 8%
    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.08),
      context.cs.surface,
    );

    const sheetRadius = BorderRadius.all(Radius.circular(4));

    return SizedBox(
      width: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. FOLIO SHEET (120 wide x 152 tall)
          SizedBox(
            width: 120,
            height: 152,
            child: Material(
              color: parchmentBg,
              shape: RoundedRectangleBorder(
                borderRadius: sheetRadius,
                side: BorderSide(color: goldColor, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: sheetRadius,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 8.0,
                    right: 8.0,
                    top: 7.0,
                    bottom: 9.0,
                  ),
                  child: Column(
                    children: [
                      // 2. DECORATIVE BAND ACROSS TOP (11px tall)
                      Container(
                        height: 11,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: goldColor, width: 1.0),
                            bottom: BorderSide(color: goldColor, width: 1.0),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(
                            6,
                            (_) => Transform.rotate(
                              angle: math.pi / 4,
                              child: Container(
                                width: 5,
                                height: 5,
                                color: goldColor,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // 3. IMAGE WITH 1PX GOLD OUTLINE AND 2PX GAP
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(2.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: goldColor, width: 1.0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: image,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. GAP BELOW SHEET (8px)
          const SizedBox(height: 8),

          // 5. TEXT AREA (Category in gold 11sp + Title in 12sp serif, maxLines 2)
          SizedBox(
            height: 68,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  categoryLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: goldColor,
                    fontFamilyFallback: isAmharic ? ethiopicFallbacks : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (context.tt.bodyMedium ?? const TextStyle()).copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.cs.onSurface,
                    fontFamilyFallback: isAmharic ? ethiopicFallbacks : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
