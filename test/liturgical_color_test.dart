import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/utils/liturgical_color.dart';

void main() {
  test('liturgical colors follow the Roman Catholic calendar', () {
    expect(
      liturgicalColorForDate(DateTime(2026, 11, 22)),
      LiturgicalColor.white,
      reason: 'Christ the King',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 11, 23)),
      LiturgicalColor.green,
      reason: 'Ordinary Time',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 12, 6)),
      LiturgicalColor.violet,
      reason: 'Second Sunday of Advent',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 12, 8)),
      LiturgicalColor.white,
      reason: 'Immaculate Conception',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 12, 10)),
      LiturgicalColor.violet,
      reason: 'Advent weekday',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 12, 13)),
      LiturgicalColor.rose,
      reason: 'Gaudete Sunday',
    );
    expect(
      liturgicalColorForDate(DateTime(2026, 12, 25)),
      LiturgicalColor.white,
      reason: 'Christmas',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 1, 1)),
      LiturgicalColor.white,
      reason: 'Mary, Mother of God',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 2, 10)),
      LiturgicalColor.violet,
      reason: 'Ash Wednesday',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 3, 7)),
      LiturgicalColor.rose,
      reason: 'Laetare Sunday',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 3, 21)),
      LiturgicalColor.red,
      reason: 'Palm Sunday',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 3, 26)),
      LiturgicalColor.red,
      reason: 'Good Friday',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 3, 28)),
      LiturgicalColor.white,
      reason: 'Easter Sunday',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 5, 16)),
      LiturgicalColor.red,
      reason: 'Pentecost',
    );
    expect(
      liturgicalColorForDate(DateTime(2027, 6, 15)),
      LiturgicalColor.green,
      reason: 'Ordinary Time',
    );
  });
}
