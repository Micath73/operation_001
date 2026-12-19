import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:operation_001/theme/home_palette.dart';
import 'package:operation_001/theme_tokens.dart';

const double kWaveAmplitude = 1.0;

/// The organic wave transition widget placed at the bottom of the homepage hero.
class HomeHeroWave extends StatelessWidget {
  const HomeHeroWave({
    super.key,
    this.height = 56.0,
    this.collapseFactor,
    this.sheetColor,
  });

  final double height;
  final double? collapseFactor;
  final Color? sheetColor;

  @visibleForTesting
  static double waveScaleFor({
    required double maxExtent,
    required double minExtent,
    required double currentExtent,
  }) {
    final range = maxExtent - minExtent;
    if (range <= 0.5) return 0.0;
    final t = ((maxExtent - currentExtent) / range).clamp(
      0.0,
      1.0,
    ); // 0 expanded -> 1 collapsed
    final u = (t / 0.75).clamp(0.0, 1.0); // wave fully flat by t = 0.75
    final byCurve = 1.0 - Curves.easeInOutCubic.transform(u);
    final byRoom = ((currentExtent - minExtent) / 40.0).clamp(
      0.0,
      1.0,
    ); // never rises into the pinned toolbar
    return math.min(byCurve, byRoom);
  }

  static double _scaleForT(double t) {
    final u = (t / 0.75).clamp(0.0, 1.0);
    return 1.0 - Curves.easeInOutCubic.transform(u);
  }

  @override
  Widget build(BuildContext context) {
    final pageColor = sheetColor ?? HomePalette.page(context);
    final goldColor = context.app.goldDecorative;

    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (settings == null) {
      assert(() {
        debugPrint(
          '⚠️ HomeHeroWave: FlexibleSpaceBarSettings not found in context.',
        );
        return true;
      }());
    }

    final double s;
    if (collapseFactor != null) {
      // Test override: replaces the collapse fraction t.
      s = _scaleForT(collapseFactor!);
    } else if (settings == null) {
      s = 1.0;
    } else {
      s = waveScaleFor(
        maxExtent: settings.maxExtent,
        minExtent: settings.minExtent,
        currentExtent: settings.currentExtent,
      );
    }

    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: HomeHeroWavePainter(
            sheetColor: pageColor,
            goldColor: goldColor,
            waveScale: s,
          ),
        ),
      ),
    );
  }
}

class HomeHeroWavePainter extends CustomPainter {
  final Color sheetColor;
  final Color goldColor;
  @visibleForTesting
  final double waveScale;

  HomeHeroWavePainter({
    required this.sheetColor,
    required this.goldColor,
    required this.waveScale,
  });

  static ({Path fill, Path ribbon}) buildPaths(Size size, double s) {
    final w = size.width, h = size.height; // h == 56
    double y(double v) => h - s * v; // v = dp above the bottom edge
    // One smooth sweep: rises from the left over the lower dome (crest
    // center-left) then curves down toward the right edge.
    final top = Path()
      ..moveTo(0, y(24))
      ..cubicTo(0.16 * w, y(24), 0.24 * w, y(38), 0.42 * w, y(38))
      ..cubicTo(0.60 * w, y(38), 0.76 * w, y(20), w, y(16));
    final fill = Path.from(top)
      ..lineTo(w, h + 1)
      ..lineTo(0, h + 1)
      ..close(); // +1 kills the hairline seam
    const kRibbonMax = 8.0;
    final r = kRibbonMax * s; // 8 dp max thickness at the crest
    final o = 0.75 * s; // 0.75 dp overlap into the cream, no AA gap
    final ribbon = Path()
      ..moveTo(0, y(24))
      ..cubicTo(
        0.16 * w,
        y(24) - 0.35 * r,
        0.24 * w,
        y(38) - r,
        0.42 * w,
        y(38) - r,
      )
      ..cubicTo(0.60 * w, y(38) - r, 0.76 * w, y(20) - 0.35 * r, w, y(16))
      ..lineTo(w, y(16) + o)
      ..cubicTo(0.76 * w, y(20) + o, 0.60 * w, y(38) + o, 0.42 * w, y(38) + o)
      ..cubicTo(0.24 * w, y(38) + o, 0.16 * w, y(24) + o, 0, y(24) + o)
      ..close(); // tapered crescent
    return (fill: fill, ribbon: ribbon);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paths = buildPaths(size, waveScale);

    // 1. Fill with sheetColor, isAntiAlias true
    final fillPaint = Paint()
      ..color = sheetColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(paths.fill, fillPaint);

    // 2. Ribbon with a shader, painted AFTER the fill.
    // Warm the theme gold toward liturgical gold by nudging its HSL rather
    // than introducing a new palette constant.
    final goldHsl = HSLColor.fromColor(goldColor);
    final warmGold = goldHsl
        .withHue(42.0)
        .withSaturation((goldHsl.saturation + 0.12).clamp(0.0, 1.0))
        .withLightness(
          (goldHsl.lightness + (goldHsl.lightness < 0.5 ? 0.03 : -0.02)).clamp(
            0.0,
            1.0,
          ),
        )
        .toColor();
    final isDark = sheetColor.computeLuminance() < 0.2;
    final hi = Color.lerp(warmGold, Colors.white, isDark ? 0.60 : 0.45)!;
    final lo = Color.lerp(warmGold, Colors.black, 0.22)!;
    final shader = LinearGradient(
      colors: [hi, warmGold, lo, warmGold, hi],
      stops: const [0, 0.25, 0.5, 0.75, 1],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final ribbonPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(paths.ribbon, ribbonPaint);
  }

  @override
  bool shouldRepaint(covariant HomeHeroWavePainter oldDelegate) {
    return oldDelegate.sheetColor != sheetColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.waveScale != waveScale;
  }
}
