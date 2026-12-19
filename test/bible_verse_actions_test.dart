import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/bible_verse_action_panel.dart';
import 'package:operation_001/widgets/verse_highlight_palette.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget host({
    required double width,
    required bool amharic,
    double textScale = 1,
    Set<int> selected = const {1, 3, 5},
    Map<int, String> highlights = const {},
    ValueChanged<String>? onApplyColor,
    ValueChanged<String>? onRemoveColor,
    VoidCallback? onNote,
    VoidCallback? onSave,
    VoidCallback? onCopy,
    VoidCallback? onShare,
    VoidCallback? onClose,
    bool dark = false,
  }) {
    return MaterialApp(
      locale: Locale(amharic ? 'am' : 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: BibleVerseActionPanel(
                reference: '2 Chronicles 36:14-16, 19-23',
                translation: 'Douay-Rheims (1899)',
                selectedVerses: selected,
                verseHighlights: highlights,
                onApplyColor: onApplyColor ?? (_) {},
                onRemoveColor: onRemoveColor ?? (_) {},
                onClose: onClose ?? () {},
                onNote: onNote ?? () {},
                onSave: onSave ?? () {},
                onCopy: onCopy ?? () {},
                onShare: onShare ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder checkOn(String key) {
    return find.descendant(
      of: find.byKey(ValueKey('bible-highlight-color-$key')),
      matching: find.byIcon(Icons.check_rounded),
    );
  }

  testWidgets(
    'action panel never overflows at 320/360/411, EN/AM, scale 1-1.5',
    (tester) async {
      for (final width in [320.0, 360.0, 411.0]) {
        for (final amharic in [false, true]) {
          for (final textScale in [1.0, 1.3, 1.5]) {
            await tester.pumpWidget(
              host(width: width, amharic: amharic, textScale: textScale),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'width=$width amharic=$amharic scale=$textScale',
            );
            expect(
              find.byKey(const ValueKey('bible-action-panel')),
              findsOneWidget,
            );
            for (final color in VerseHighlightPalette.all) {
              expect(
                find.byKey(ValueKey('bible-highlight-color-${color.key}')),
                findsOneWidget,
              );
            }
          }
        }
      }
    },
  );

  testWidgets('Note, Save, Copy, Share and Close callbacks fire', (
    tester,
  ) async {
    var note = 0;
    var save = 0;
    var copy = 0;
    var share = 0;
    var close = 0;
    await tester.pumpWidget(
      host(
        width: 411,
        amharic: false,
        onNote: () => note++,
        onSave: () => save++,
        onCopy: () => copy++,
        onShare: () => share++,
        onClose: () => close++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bible-action-note')));
    await tester.tap(find.byKey(const ValueKey('bible-action-save')));
    await tester.tap(find.byKey(const ValueKey('bible-action-copy')));
    await tester.tap(find.byKey(const ValueKey('bible-action-share')));
    await tester.tap(find.byKey(const ValueKey('bible-panel-close')));
    await tester.pump();

    expect(note, 1);
    expect(save, 1);
    expect(copy, 1);
    expect(share, 1);
    expect(close, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tapping a color applies it and tapping the active one removes it',
    (tester) async {
      final applied = <String>[];
      final removed = <String>[];
      await tester.pumpWidget(
        host(
          width: 411,
          amharic: false,
          selected: const {1, 2},
          highlights: const {1: 'gold', 2: 'gold'},
          onApplyColor: applied.add,
          onRemoveColor: removed.add,
        ),
      );
      await tester.pumpAndSettle();

      expect(checkOn('gold'), findsOneWidget);
      expect(checkOn('sage'), findsNothing);

      // Active color removes the highlight.
      await tester.tap(
        find.byKey(const ValueKey('bible-highlight-color-gold')),
      );
      await tester.pump();
      expect(removed, ['gold']);
      expect(applied, isEmpty);

      // Another color applies to the whole selection.
      await tester.tap(
        find.byKey(const ValueKey('bible-highlight-color-rose')),
      );
      await tester.pump();
      expect(applied, ['rose']);
      expect(removed, ['gold']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('mixed highlight colors show no active check', (tester) async {
    await tester.pumpWidget(
      host(
        width: 411,
        amharic: false,
        selected: const {1, 2, 3},
        highlights: const {1: 'gold', 2: 'sage', 3: 'gold'},
      ),
    );
    await tester.pumpAndSettle();

    for (final color in VerseHighlightPalette.all) {
      expect(checkOn(color.key), findsNothing, reason: color.key);
    }
    final panel = tester.widget<BibleVerseActionPanel>(
      find.byType(BibleVerseActionPanel),
    );
    expect(panel.activeColorKey, isNull);
  });

  testWidgets('color circles are localized and labelled for accessibility', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('am'));
    await tester.pumpWidget(
      host(width: 411, amharic: true, selected: const {1}),
    );
    await tester.pumpAndSettle();

    expect(
      find.byTooltip(l10n.bibleHighlightColor(l10n.bibleHighlightGold)),
      findsOneWidget,
    );
    expect(
      find.byTooltip(l10n.bibleHighlightColor(l10n.bibleHighlightLavender)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('palette tint uses theme-aware alpha and stable keys', (
    tester,
  ) async {
    late BuildContext lightContext;
    late BuildContext darkContext;
    Color? lightTint;
    Color? darkTint;
    Color? noneTint;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Column(
          children: [
            Builder(
              builder: (context) {
                lightContext = context;
                lightTint = VerseHighlightPalette.tint(context, 'gold');
                noneTint = VerseHighlightPalette.tint(context, null);
                return const SizedBox();
              },
            ),
            Theme(
              data: AppTheme.darkTheme,
              child: Builder(
                builder: (context) {
                  darkContext = context;
                  darkTint = VerseHighlightPalette.tint(context, 'gold');
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
    expect(lightContext, isNotNull);
    expect(darkContext, isNotNull);

    expect(VerseHighlightPalette.all.map((c) => c.key), [
      'gold',
      'sage',
      'sky',
      'rose',
      'lavender',
    ]);
    expect(lightTint, VerseHighlightPalette.gold.base.withValues(alpha: 0.35));
    expect(darkTint, VerseHighlightPalette.gold.base.withValues(alpha: 0.30));
    expect(noneTint, Colors.transparent);
    expect(VerseHighlightPalette.byKey('unknown'), isNull);
  });
}
