import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/lesson_navigator.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/screens/lesson_detail_screen.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:operation_001/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LanguageController.instance.setLanguage('en');
    LessonNoteRepository.instance.debugSeed(const []);
  });

  test(
    'LessonNavigator resolves Trinity lesson by asset path and bare id',
    () {
      const lessonAsset =
          'assets/json/lessons/trinity_one_god_three_persons.json';

      final byAsset = LessonNavigator.resolveLesson(lessonAsset);
      expect(byAsset.imagePath, 'assets/Catechism/ethio_holy.jpg');
      expect(byAsset.titleAm, isNotNull);
      expect(byAsset.titleAm, isNotEmpty);
      expect(byAsset.category, 'Catechism');
      expect(byAsset.jsonAsset, lessonAsset);

      final byId = LessonNavigator.resolveLesson(
        'trinity_one_god_three_persons',
      );
      expect(byId.imagePath, 'assets/Catechism/ethio_holy.jpg');
      expect(byId.jsonAsset, lessonAsset);
      expect(byId.text, byAsset.text);
    },
  );

  test('LessonNavigator enriches partial NovenaCombo and Eucharist lesson', () {
    const partial = NovenaCombo(
      text: '',
      imagePath: '',
      category: '',
      jsonAsset: 'assets/json/lessons/sacrament_of_the_eucharist.json',
    );
    final enriched = LessonNavigator.resolveLesson(partial);
    expect(enriched.imagePath, 'assets/Devotions & Sacraments/Adoration.jpg');
    expect(enriched.text, isNotEmpty);
    expect(enriched.titleAm, isNotEmpty);
    expect(enriched.category, 'Devotions');
  });

  testWidgets(
    'Opening Trinity lesson from a note shows ethio_holy.jpg header and scrolls to paragraph',
    (tester) async {
      const lessonAsset =
          'assets/json/lessons/trinity_one_god_three_persons.json';
      final note = LessonNote(
        id: 1,
        lessonId: lessonAsset,
        lessonTitle: 'The Trinity: One God in Three Persons',
        lessonTitleAm: 'ቅድስት ሥላሴ፦ በሦስት አካላት አንድ አምላክ',
        blockIndex: 6,
        quotedText: 'The Church distinguishes between theology and economy.',
        body: 'Saved reflection on Trinity',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
      final repository = LessonNoteRepository()..debugSeed([note]);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: Scaffold(body: NotesView(repository: repository)),
        ),
      );
      await tester.pumpAndSettle();

      // Open note editor sheet from NotesView, then tap "Open lesson".
      await tester.tap(find.text('Saved reflection on Trinity'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open lesson'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(LessonDetailScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('lesson-hero-fallback')), findsNothing);

      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images, isNotEmpty);
      final hasExpectedHeaderImage = images.any((img) {
        final provider = img.image;
        return provider is AssetImage &&
            provider.assetName == 'assets/Catechism/ethio_holy.jpg';
      });
      expect(hasExpectedHeaderImage, isTrue);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.pixels, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final mode = theme.brightness == Brightness.light ? 'light' : 'dark';

    testWidgets(
      'Fallback header renders theme gradient and title when unresolved ($mode)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: theme,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const ValueKey('open-unresolved'),
                  onPressed: () => LessonNavigator.open(
                    context,
                    // No JSON asset: the lesson cannot be resolved or loaded,
                    // so the fallback header must render.
                    const NovenaCombo(
                      text: '',
                      imagePath: '',
                      category: '',
                    ),
                    fallbackTitle: 'Test Unresolved Lesson',
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('open-unresolved')));
        await tester.pumpAndSettle();

        expect(find.byType(LessonDetailScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('lesson-hero-fallback')),
          findsOneWidget,
        );
        expect(find.text('Test Unresolved Lesson'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
