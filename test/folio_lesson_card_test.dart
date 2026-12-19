import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/folio_lesson_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('FolioLessonCard Widget & Layout Tests', () {
    const veryLongEnglishTitle =
        'Original Sin and Human Nature: A Deliberately Very Long Title For Testing Overflow Across Multiple Scaled Text Sizes';
    const sampleCategory = 'Catechism';
    const amharicTitle = 'የሰው ተፈጥሮ እና የመጀመሪያው ኃጢአት';
    const amharicCategory = 'ቀኖና ትምህርት';

    final testTextScales = [1.0, 1.3, 1.5, 2.0];
    final testWidths = [320.0, 411.0];
    final themes = [AppTheme.lightTheme, AppTheme.darkTheme];

    for (final theme in themes) {
      final themeName = theme.brightness == Brightness.light ? 'Light' : 'Dark';

      for (final width in testWidths) {
        for (final textScale in testTextScales) {
          testWidgets(
            'Renders without exceptions ($themeName theme, width $width, textScale $textScale, English long title)',
            (WidgetTester tester) async {
              tester.view.physicalSize = Size(width * 2, 800 * 2);
              tester.view.devicePixelRatio = 2.0;
              addTearDown(tester.view.resetPhysicalSize);

              await tester.pumpWidget(
                MaterialApp(
                  theme: theme,
                  builder: (context, child) {
                    return MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(textScale)),
                      child: Scaffold(body: Center(child: child)),
                    );
                  },
                  home: FolioLessonCard(
                    title: veryLongEnglishTitle,
                    category: sampleCategory,
                    imageWidget: Container(color: Colors.blueGrey),
                    onTap: () {},
                  ),
                ),
              );

              expect(tester.takeException(), isNull);
            },
          );

          testWidgets(
            'Renders without exceptions ($themeName theme, width $width, textScale $textScale, Amharic)',
            (WidgetTester tester) async {
              tester.view.physicalSize = Size(width * 2, 800 * 2);
              tester.view.devicePixelRatio = 2.0;
              addTearDown(tester.view.resetPhysicalSize);

              await tester.pumpWidget(
                MaterialApp(
                  theme: theme,
                  builder: (context, child) {
                    return MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(textScale)),
                      child: Scaffold(body: Center(child: child)),
                    );
                  },
                  home: FolioLessonCard(
                    title: amharicTitle,
                    category: amharicCategory,
                    isAmharic: true,
                    imageWidget: Container(color: Colors.brown),
                    onTap: () {},
                  ),
                ),
              );

              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    testWidgets('folioRowHeight calculation test', (WidgetTester tester) async {
      for (final textScale in [1.0, 1.3, 1.5, 2.0]) {
        for (final isAmharic in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(textScale)),
                  child: Builder(
                    builder: (ctx) {
                      final textScaler = MediaQuery.textScalerOf(ctx);
                      final rowH = folioRowHeight(ctx, isAmharic: isAmharic);
                      // Must be at least sheet height + gap + category + 2 lines of title
                      final titleLineHeight = isAmharic
                          ? FolioCardSpec.titleLineHeightAm
                          : FolioCardSpec.titleLineHeightEn;
                      final minExpected =
                          FolioCardSpec.sheetHeight +
                          FolioCardSpec.gapBelowSheet +
                          textScaler.scale(11 * 1.3) +
                          FolioCardSpec.gapBelowCategory +
                          (2 * textScaler.scale(12 * titleLineHeight));
                      expect(rowH >= minExpected, isTrue);
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
              home: const Scaffold(),
            ),
          );
        }
      }
    });
  });
}
