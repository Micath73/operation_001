import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_block.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/repositories/lesson_repository.dart';
import 'package:operation_001/screens/lesson_detail_screen.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/app_toast.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const asset = 'assets/json/lessons/trinity_one_god_three_persons.json';

  setUp(() async {
    AppToast.dismiss();
    SharedPreferences.setMockInitialValues({});
    await LanguageController.instance.setLanguage('en');
    LessonNoteRepository.instance.debugSeed(const []);
  });

  Future<void> pumpLesson(WidgetTester tester, {int? initialBlockIndex}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.lightTheme,
        home: LessonDetailScreen(
          lessonItem: const NovenaCombo(
            text: 'The Trinity',
            titleAm: 'ቅድስት ሥላሴ',
            imagePath: '',
            category: 'Catechism',
            jsonAsset: asset,
          ),
          initialBlockIndex: initialBlockIndex,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollSheetTo(WidgetTester tester, Finder target) async {
    final scrollable = find
        .descendant(
          of: find.byKey(const ValueKey('lesson-notes-sheet')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(target, 180, scrollable: scrollable);
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a paragraph opens the floating block action bar', (
    tester,
  ) async {
    final lesson = await LessonRepository.instance.loadLesson(asset);
    final paragraph = lesson.blocks[1] as ParagraphBlock;

    await pumpLesson(tester);
    final finder = find.text(paragraph.text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();

    final bar = find.byKey(const ValueKey('block-action-bar'));
    expect(bar, findsOneWidget);
    expect(
      find.descendant(of: bar, matching: find.text('Note')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Copy')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Share')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolling dismisses the floating block action bar', (
    tester,
  ) async {
    final lesson = await LessonRepository.instance.loadLesson(asset);
    final paragraph = lesson.blocks[1] as ParagraphBlock;

    await pumpLesson(tester);
    final finder = find.text(paragraph.text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('block-action-bar')), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -160));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('block-action-bar')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a block note indicator opens the existing note editor', (
    tester,
  ) async {
    final lesson = await LessonRepository.instance.loadLesson(asset);
    final paragraph = lesson.blocks[1] as ParagraphBlock;
    LessonNoteRepository.instance.debugSeed([
      LessonNote(
        id: 7,
        lessonId: asset,
        lessonTitle: 'The Trinity',
        lessonTitleAm: 'ቅድስት ሥላሴ',
        blockIndex: 1,
        quotedText: blockPlainText(paragraph),
        body: 'A note on the opening paragraph.',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    ]);

    await pumpLesson(tester);
    final badge = find.byKey(const ValueKey('block-note-badge'));
    await tester.ensureVisible(badge);
    await tester.pumpAndSettle();
    expect(badge, findsOneWidget);

    await tester.tap(badge);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-notes-sheet')), findsOneWidget);
    expect(find.text('Edit note'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('lesson-note-field')),
    );
    expect(field.controller?.text, 'A note on the opening paragraph.');
    expect(tester.takeException(), isNull);
  });

  testWidgets('multiple block notes open the latest note with others listed', (
    tester,
  ) async {
    final lesson = await LessonRepository.instance.loadLesson(asset);
    final paragraph = lesson.blocks[1] as ParagraphBlock;
    LessonNoteRepository.instance.debugSeed([
      LessonNote(
        id: 1,
        lessonId: asset,
        lessonTitle: 'The Trinity',
        blockIndex: 1,
        quotedText: blockPlainText(paragraph),
        body: 'First note',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
      LessonNote(
        id: 2,
        lessonId: asset,
        lessonTitle: 'The Trinity',
        blockIndex: 1,
        quotedText: blockPlainText(paragraph),
        body: 'Second note',
        createdAt: DateTime(2026, 1, 2),
        updatedAt: DateTime(2026, 1, 2),
      ),
    ]);

    await pumpLesson(tester);
    final badge = find.byKey(const ValueKey('block-note-badge'));
    await tester.ensureVisible(badge);
    await tester.pumpAndSettle();
    await tester.tap(badge);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lesson-notes-sheet')), findsOneWidget);
    expect(find.text('Edit note'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('lesson-note-field')),
    );
    expect(field.controller?.text, 'Second note');
    expect(find.byKey(const ValueKey('lesson-note-card-2')), findsNothing);
    await scrollSheetTo(
      tester,
      find.byKey(const ValueKey('lesson-note-card-1')),
    );
    expect(find.byKey(const ValueKey('lesson-note-card-1')), findsOneWidget);
    expect(find.text('First note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the notes chip opens list mode with a count badge', (
    tester,
  ) async {
    LessonNoteRepository.instance.debugSeed([
      LessonNote(
        id: 9,
        lessonId: asset,
        lessonTitle: 'The Trinity',
        blockIndex: 1,
        body: 'A saved reflection',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    ]);

    await pumpLesson(tester);
    expect(
      find.byKey(const ValueKey('lesson-notes-chip-count')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('lesson-notes-chip')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lesson-notes-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-note-field')), findsNothing);
    expect(find.byKey(const ValueKey('lesson-note-card-9')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Add note menu action opens a blank editor', (tester) async {
    await pumpLesson(tester);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lesson-notes-sheet')), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('lesson-note-field')),
    );
    expect(field.controller?.text, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an initial block index scrolls down without errors', (
    tester,
  ) async {
    await pumpLesson(tester, initialBlockIndex: 6);
    await tester.pump(const Duration(seconds: 2));

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Copy on the block action bar shows a confirmation toast', (
    tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final lesson = await LessonRepository.instance.loadLesson(asset);
    final paragraph = lesson.blocks[1] as ParagraphBlock;

    await pumpLesson(tester);
    final finder = find.text(paragraph.text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();

    final bar = find.byKey(const ValueKey('block-action-bar'));
    await tester.tap(find.descendant(of: bar, matching: find.text('Copy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('app-toast')), findsOneWidget);
    expect(find.text('Copied'), findsOneWidget);
    expect(find.byKey(const ValueKey('block-action-bar')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reset text size shows a toast above the closing sheet', (
    tester,
  ) async {
    await pumpLesson(tester);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset text size'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('app-toast')), findsOneWidget);
    expect(find.text('Text size reset'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded callout copies its localized title and full text', (
    tester,
  ) async {
    String? copiedText;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final arguments = call.arguments as Map<Object?, Object?>?;
        copiedText = arguments?['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final lesson = await LessonRepository.instance.loadLesson(asset);
    final callout = lesson.blocks.whereType<CalloutBlock>().first;

    await pumpLesson(tester);
    final title = find.text(callout.title!);
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();

    final copy = find.byKey(const ValueKey('reference-copy'));
    expect(copy, findsOneWidget);
    await tester.tap(copy);
    await tester.pump(const Duration(milliseconds: 300));

    expect(copiedText, '${callout.title}\n\n${callout.text}');
    expect(find.byKey(const ValueKey('reference-copy')), findsOneWidget);
    expect(find.text('Copied'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
