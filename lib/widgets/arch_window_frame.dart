import 'package:flutter/material.dart';
import 'package:operation_001/theme_tokens.dart';

/// A shared card frame featuring an arch window image clipping
/// (large top corner radii, smaller bottom corner radii) inside an outer
/// surface card with a gold decorative border hairline.
class ArchWindowFrame extends StatelessWidget {
  final Widget image;
  final Widget child;
  final VoidCallback? onTap;
  final double width;
  final double imageHeight;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;

  const ArchWindowFrame({
    super.key,
    required this.image,
    required this.child,
    this.onTap,
    this.width = 132,
    this.imageHeight = 150,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(6.0),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: backgroundColor ?? context.cs.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: context.app.goldDecorative.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: imageHeight,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(60),
                      topRight: Radius.circular(60),
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                    child: image,
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
