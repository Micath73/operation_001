import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/models/lesson_block.dart';
import 'package:operation_001/repositories/lesson_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Trinity lesson JSON parses all 37 blocks with Amharic fields', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final lesson = await LessonRepository.instance.loadLesson(
      'assets/json/lessons/trinity_one_god_three_persons.json',
    );
    expect(lesson, isNotNull);
    expect(lesson.blocks.length, 37);
    expect(lesson.titleAm, 'ቅድስት ሥላሴ፦ በሦስት አካላት አንድ አምላክ');
  });

  testWidgets(
    'localized helper switches correctly based on LanguageController',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      await LanguageController.instance.setLanguage('am');
      expect(localized('English', 'Amharic'), 'Amharic');
      expect(localized('English', null), 'English');
      expect(localized('English', '   '), 'English');

      await LanguageController.instance.setLanguage('en');
      expect(localized('English', 'Amharic'), 'English');

      await LanguageController.instance.setLanguage('am');
    },
  );
}
