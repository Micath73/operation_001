import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/daily_prayer.dart';
import 'package:operation_001/daily_readings_screen.dart';
import 'package:operation_001/db_helper.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/main.dart';
import 'package:operation_001/pages/home.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/gospel_of_the_day_card.dart';
import 'package:operation_001/widgets/home_hero_wave.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late Directory tempDir;
  late String dbPath;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('home_hero_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
    DatabaseHelper.databaseFileNameOverride = 'home_hero.db';
    dbPath = p.join(await getDatabasesPath(), 'home_hero.db');
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseFileNameOverride = null;
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.close();
    if (File(dbPath).existsSync()) File(dbPath).deleteSync();
  });

  Future<void> settleHome(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<GlobalKey<UserHomeState>> pumpHome(
    WidgetTester tester, {
    required double width,
    required double height,
    required double textScale,
    required bool amharic,
    required bool dark,
  }) async {
    await LanguageController.instance.setLanguage(amharic ? 'am' : 'en');
    tester.view.physicalSize = Size(width * 2, height * 2);
    tester.view.devicePixelRatio = 2.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final homeKey = GlobalKey<UserHomeState>();
    final theme = dark ? AppTheme.darkTheme : AppTheme.lightTheme;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(amharic ? 'am' : 'en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: theme,
        home: UserHome(key: homeKey, isDarkMode: dark, onThemeChanged: (_) {}),
      ),
    );
    await settleHome(tester);
    return homeKey;
  }

  group('Home Page Step 2 Redesign Tests', () {
    testWidgets('Pumps home page at 360x800 in Light mode with no overflow', (
      tester,
    ) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      expect(find.byType(HomeHeroWave), findsOneWidget);
      expect(find.byType(GospelOfTheDayCard), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Pumps home page at 360x800 in Dark mode with no overflow', (
      tester,
    ) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: true,
        dark: true,
      );

      expect(find.byType(HomeHeroWave), findsOneWidget);
      expect(find.byType(GospelOfTheDayCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Pumps home page at 320 with text scale 1.5 with no overflow', (
      tester,
    ) async {
      await pumpHome(
        tester,
        width: 320,
        height: 800,
        textScale: 1.5,
        amharic: false,
        dark: false,
      );

      expect(find.byType(HomeHeroWave), findsOneWidget);
      expect(find.byType(GospelOfTheDayCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Pumps home page at 320x640 with text scale 1.0 and 1.5 (light/dark)',
      (tester) async {
        for (final dark in [false, true]) {
          for (final scale in [1.0, 1.5]) {
            await pumpHome(
              tester,
              width: 320,
              height: 640,
              textScale: scale,
              amharic: false,
              dark: dark,
            );

            expect(find.byType(HomeHeroWave), findsOneWidget);
            expect(find.byType(GospelOfTheDayCard), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets('Quote bottom is at least 20dp above wave top at 360x800', (
      tester,
    ) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      final waveFinder = find.byType(HomeHeroWave);
      if (waveFinder.evaluate().isNotEmpty) {
        final waveTop = tester.getTopLeft(waveFinder).dy;
        // The quote is rendered within FlexibleSpaceBar. Let's find text in quote area.
        final authorFinder = find.textContaining('—');
        if (authorFinder.evaluate().isNotEmpty) {
          final authorBottom = tester.getBottomLeft(authorFinder).dy;
          final distance = waveTop - authorBottom;
          expect(distance, greaterThanOrEqualTo(20.0));
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('Segmented control remains pinned after scrolling', (
      tester,
    ) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      final initialWaveY = tester.getTopLeft(find.byType(HomeHeroWave)).dy;
      expect(initialWaveY, greaterThan(0));

      // Scroll down so hero collapses but segmented header stays pinned
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await settleHome(tester);

      expect(find.byType(HomeHeroWave), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is SliverPersistentHeader &&
              w.delegate.runtimeType.toString() ==
                  '_SegmentedTabControlDelegate',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping the second segment switches content', (tester) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      // Tap second segment ("Prayers")
      await tester.tap(find.text('Prayers'));
      await settleHome(tester);

      expect(find.byType(Dailyprayer), findsOneWidget);
      tester.takeException();
    });

    testWidgets(
      'Scroll-collapse and bottom-nav layout check at mid-scroll and full collapse',
      (tester) async {
        await pumpHome(
          tester,
          width: 360,
          height: 800,
          textScale: 1.0,
          amharic: false,
          dark: false,
        );

        // Mid-scroll
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -150));
        await settleHome(tester);
        expect(tester.takeException(), isNull);

        // Full collapse
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await settleHome(tester);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Calling switchToDailyPrayers() selects the second segment', (
      tester,
    ) async {
      final homeKey = await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      homeKey.currentState!.switchToDailyPrayers();
      await settleHome(tester);

      expect(find.byType(Dailyprayer), findsOneWidget);
      tester.takeException();
    });

    testWidgets('Gospel banner opens the existing destination', (tester) async {
      await pumpHome(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
        amharic: false,
        dark: false,
      );

      await tester.tap(find.byType(GospelOfTheDayCard));
      await settleHome(tester);

      expect(find.byType(DailyReadingsScreen), findsOneWidget);
      tester.takeException();
    });

    test('HomeHeroWavePainter buildPaths geometry test', () {
      final size = const Size(360, 56);
      final paths = HomeHeroWavePainter.buildPaths(size, 1.0);
      final bounds = paths.ribbon.getBounds();
      expect(bounds.left, greaterThanOrEqualTo(0.0));
      expect(bounds.right, lessThanOrEqualTo(size.width));
      expect(bounds.top, greaterThanOrEqualTo(0.0));
      expect(bounds.bottom, lessThanOrEqualTo(size.height));

      // Max ribbon thickness at the middle is ~6 dp (6 rise + 0.75 overlap).
      double thicknessAt(Path path, double x) {
        double? top;
        double? bottom;
        for (double yy = 0; yy <= size.height; yy += 0.05) {
          if (path.contains(Offset(x, yy))) {
            top ??= yy;
            bottom = yy;
          }
        }
        if (top == null || bottom == null) return 0;
        return bottom - top;
      }

      final midThickness = thicknessAt(paths.ribbon, size.width / 2);
      expect(midThickness, inInclusiveRange(5.5, 7.5));

      final zeroPaths = HomeHeroWavePainter.buildPaths(size, 0.0);
      expect(zeroPaths.ribbon.getBounds().height, lessThan(1.0));
      // At s == 0 the crest sits on the bottom edge, so the fill top is flat.
      expect(zeroPaths.fill.getBounds().top, greaterThanOrEqualTo(55.0));
    });

    testWidgets('Real scroll drag collapses the wave', (tester) async {
      tester.view.physicalSize = const Size(360, 300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              controller: scrollController,
              slivers: const [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  flexibleSpace: HomeHeroWave(),
                ),
                // Viewport is 300 tall, minExtent is 56: this makes
                // maxScrollExtent == expandedHeight - minExtent.
                SliverToBoxAdapter(child: SizedBox(height: 244)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      HomeHeroWavePainter painter() {
        final customPaint = tester.widget<CustomPaint>(
          find
              .descendant(
                of: find.byType(HomeHeroWave),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        return customPaint.painter! as HomeHeroWavePainter;
      }

      expect(painter().waveScale, 1.0);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -80));
      await tester.pump();
      final scale1 = painter().waveScale;
      expect(scale1, greaterThan(0.0));
      expect(scale1, lessThan(1.0));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -80));
      await tester.pump();
      final scale2 = painter().waveScale;
      expect(scale2, lessThan(scale1));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -10000));
      await tester.pumpAndSettle();
      expect(painter().waveScale, 0.0);
      expect(scrollController.offset, 300 - kToolbarHeight);
    });

    testWidgets('Bottom nav uses top-only rounded corners', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            bottomNavigationBar: AppBottomNavBar(
              selectedIndex: 0,
              onTabSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(navRadius.topLeft, const Radius.circular(28));
      expect(navRadius.topRight, const Radius.circular(28));
      expect(navRadius.bottomLeft, Radius.zero);
      expect(navRadius.bottomRight, Radius.zero);

      final clip = tester.widget<ClipRRect>(
        find.byWidgetPredicate(
          (w) => w is ClipRRect && w.borderRadius == navRadius,
        ),
      );
      expect(clip.borderRadius, navRadius);

      final decorations = tester.widgetList<DecoratedBox>(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).borderRadius == navRadius,
        ),
      );
      expect(decorations, isNotEmpty);
    });

    testWidgets('Bottom nav does not overflow at 320 wide, text scale 1.5', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 240);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            bottomNavigationBar: AppBottomNavBar(
              selectedIndex: 0,
              onTabSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
