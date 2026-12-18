import 'package:flutter/material.dart';
import 'theme.dart';

class AppRadii {
  static const sm = 12.0, md = 16.0, lg = 20.0, sheet = 24.0;
}

extension ThemeX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
  AppColors get app => AppColors.of(this);
}

/// One card recipe: category containers, progress cards, list groups.
class AppCardSurface extends StatelessWidget {
  const AppCardSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = AppRadii.lg,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final body = Padding(padding: padding, child: child);
    return Material(
      color: color ?? context.cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? context.cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// Tonal hero surface with edge fade and decorative circles/rings.
class HeroBannerSurface extends StatelessWidget {
  const HeroBannerSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Cohesive slate surface: blend a gentle primary wash over tonal surface
    // containers so the hero reads as one calm panel instead of a split
    // blue/gold gradient.
    final Color startColor = Color.alphaBlend(
      cs.primary.withValues(alpha: isDark ? 0.18 : 0.09),
      cs.surfaceContainerHigh,
    );
    final Color endColor = Color.alphaBlend(
      cs.primary.withValues(alpha: isDark ? 0.06 : 0.03),
      cs.surfaceContainer,
    );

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

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Stack(
          children: [
            // Soft, cool primary sheen confined to the top-left.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        cs.primary.withValues(alpha: isDark ? 0.10 : 0.05),
                        cs.primary.withValues(alpha: 0),
                      ],
                      stops: const [0.0, 0.65],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -40,
              top: -40,
              child: ornament(160, fill: cs.primary.withValues(alpha: 0.08)),
            ),
            Positioned(
              right: 10,
              top: -10,
              child: ornament(120, ring: cs.onSurface.withValues(alpha: 0.08)),
            ),
            Positioned(
              right: 30,
              bottom: -60,
              child: ornament(140, fill: cs.onSurface.withValues(alpha: 0.04)),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
