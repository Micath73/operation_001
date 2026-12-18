import 'package:flutter/material.dart';
import 'package:operation_001/theme_tokens.dart';

class SwallowTailClipper extends CustomClipper<Path> {
  const SwallowTailClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width * 0.5, size.height * 0.72);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// A prayer booklet card widget featuring a book cover with spine, stitch dots,
/// peeking page edges, and a swallow-tail ribbon marker.
class PrayerBookletCard extends StatelessWidget {
  final Widget image;
  final String categoryLabel;
  final String title;
  final VoidCallback? onTap;
  final bool isAmharic;
  final List<String>? ethiopicFallbacks;

  const PrayerBookletCard({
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
    final darkerGold = Color.lerp(goldColor, Colors.black, 0.28)!;
    final lighterGoldLine = Color.lerp(goldColor, Colors.white, 0.35)!;
    final paleStitchDot = Color.lerp(goldColor, Colors.white, 0.65)!;

    const coverRadii = BorderRadius.only(
      topLeft: Radius.circular(3),
      bottomLeft: Radius.circular(3),
      topRight: Radius.circular(10),
      bottomRight: Radius.circular(10),
    );

    final parchmentBg = Color.alphaBlend(
      goldColor.withValues(alpha: 0.12),
      context.cs.surfaceContainerHigh,
    );

    return SizedBox(
      width: 121,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // BOOK GRAPHIC (Cover, Page Edges, Ribbon)
          SizedBox(
            width: 121,
            height: 156,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. PAGE EDGES (peek out 5px right, 4px down)
                Positioned(
                  left: 5,
                  top: 4,
                  width: 116,
                  height: 140,
                  child: Container(
                    decoration: BoxDecoration(
                      color: parchmentBg,
                      borderRadius: coverRadii,
                      border: Border.all(
                        color: goldColor.withValues(alpha: 0.5),
                        width: 1.0,
                      ),
                    ),
                  ),
                ),

                // 2. RIBBON MARKER (hangs out of bottom 2/3 across)
                Positioned(
                  left: 76,
                  top: 130,
                  width: 10,
                  height: 26,
                  child: ClipPath(
                    clipper: const SwallowTailClipper(),
                    child: Container(color: goldColor),
                  ),
                ),

                // 3. BOOK COVER
                Positioned(
                  left: 0,
                  top: 0,
                  width: 116,
                  height: 140,
                  child: Material(
                    color: context.cs.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: coverRadii,
                      side: BorderSide(color: goldColor, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: coverRadii,
                      onTap: onTap,
                      child: Row(
                        children: [
                          // SPINE (14px wide strip on left)
                          Container(
                            width: 14,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: darkerGold,
                              border: Border(
                                right: BorderSide(
                                  color: lighterGoldLine,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                3,
                                (_) => Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: paleStitchDot,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // COVER IMAGE
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(9),
                                bottomRight: Radius.circular(9),
                              ),
                              child: image,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // TEXT AREA (Category + Title, fixed reserved height)
          SizedBox(
            height: 52,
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
