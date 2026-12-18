import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/models/lesson_block.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/lesson_block_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const paragraph = ParagraphBlock(
    'The mystery of the Most Holy Trinity stands at the heart of Christian belief.',
    'የቅድስት ሥላሴ ምሥጢር በክርስቲያናዊ እምነት ልብ ይገኛል።',
  );

  testWidgets('block tap and note badge invoke their callbacks', (
    tester,
  ) async {
    await LanguageController.instance.setLanguage('en');
    var blockTaps = 0;
    var noteTaps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonBlockWidget(
              block: paragraph,
              noteCount: 2,
              noteTooltip: 'Notes on this passage',
              onTap: () => blockTaps++,
              onNoteTap: () => noteTaps++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.textContaining('The mystery of the Most Holy'));
    expect(blockTaps, 1);

    await tester.tap(find.byKey(const ValueKey('block-note-badge')));
    expect(noteTaps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected and pulse states render without errors', (
    tester,
  ) async {
    await LanguageController.instance.setLanguage('en');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: LessonBlockWidget(
              block: paragraph,
              selected: true,
              pulse: true,
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });
}
