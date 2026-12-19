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

  group('LessonBlockWidget Accent Bar & Layout Tests', () {
    const scriptureBlock = ScriptureBlock(
      reference: 'John 3:16',
      referenceAm: 'ዮሐንስ 3:16',
      text: 'For God so loved the world that he gave his only Son.',
      textAm:
          'በእርሱ የሚያምን ሁሉ የዘላለም ሕይወት እንዲኖረው እንጂ እንዳይጠፋ እግዚአብሔር አንድያ ልጁን እስኪሰጥ ድረስ ዓለምን እንዲሁ ወዶአልና።',
    );

    const calloutBlock = CalloutBlock(
      title: 'CCC 254',
      titleAm: 'ትምህርተ ክርስቶስ 254',
      text:
          'The divine persons are really distinct from one another. "God is one but not solitary." "Father", "Son", "Holy Spirit" are not simply names designating modalities of the divine being, for they are really distinct from one another in their relations of origin.',
      textAm:
          'መለኮታዊ አካላት እርስ በርሳቸው በሐቅ የተለዩ ናቸው። "እግዚአብሔር አንድ ነው ነገር ግን ብቻውን አይደለም።" "አብ"፣ "ወልድ"፣ "መንፈስ ቅዱስ" በቀላሉ የመለኮታዊ ህልውና ሁኔታዎችን የሚያመለክቱ ስሞች አይደሉም፤ ምክንያቱም በምንጫቸው ግንኙነት እርስ በርሳቸው በእውነት የተለዩ ናቸው።',
    );

    testWidgets('Renders ScriptureBlock in Light mode without overflow', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await LanguageController.instance.setLanguage('en');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: LessonBlockWidget(block: scriptureBlock),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('John 3:16'), findsOneWidget);
    });

    testWidgets(
      'Renders ScriptureBlock in Dark mode in Amharic without overflow',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        await LanguageController.instance.setLanguage('am');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: LessonBlockWidget(block: scriptureBlock),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('ዮሐንስ 3:16'), findsOneWidget);

        await LanguageController.instance.setLanguage('am');
      },
    );

    testWidgets(
      'Renders CalloutBlock in Light mode with long text without overflow',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        await LanguageController.instance.setLanguage('en');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: LessonBlockWidget(block: calloutBlock),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('CCC 254'), findsOneWidget);
      },
    );

    testWidgets(
      'Renders CalloutBlock in Dark mode in Amharic with long text without overflow',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        await LanguageController.instance.setLanguage('am');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: LessonBlockWidget(block: calloutBlock),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('ትምህርተ ክርስቶስ 254'), findsOneWidget);

        await LanguageController.instance.setLanguage('am');
      },
    );
  });
}
