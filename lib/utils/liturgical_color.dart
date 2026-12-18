import 'package:flutter/material.dart';
import 'package:operation_001/l10n/app_localizations.dart';

enum LiturgicalColor { green, violet, white, red, rose }

/// Pure date-based liturgical color for the Roman (Latin) Catholic calendar.
///
/// This deliberately ignores the readings payload: the service derives a color
/// from the copyright footer, which is often absent and falls back to green.
/// That is why Advent weekdays were previously shown as green instead of violet.
LiturgicalColor liturgicalColorForDate(DateTime date) {
  // Ignore the time component so callers can pass DateTime.now().
  final day = DateTime(date.year, date.month, date.day);
  final year = day.year;

  final easter = _gregorianEaster(year);
  final advent1 = _firstSundayOfAdvent(year);
  final christTheKing = advent1.subtract(const Duration(days: 7));
  final baptism = _baptismOfTheLord(year);

  bool monthDay(int month, int dayOfMonth) =>
      day.month == month && day.day == dayOfMonth;

  // ---- Priority A: fixed feasts and solemnities that override the season ----

  // White solemnities and feasts.
  if (monthDay(1, 1)) return LiturgicalColor.white; // Mary, Mother of God
  if (monthDay(1, 6)) return LiturgicalColor.white; // Epiphany
  if (day == baptism) return LiturgicalColor.white; // Baptism of the Lord
  if (monthDay(2, 2)) return LiturgicalColor.white; // Presentation of the Lord
  if (monthDay(3, 19)) return LiturgicalColor.white; // Saint Joseph
  if (monthDay(3, 25)) return LiturgicalColor.white; // Annunciation
  if (monthDay(8, 6)) return LiturgicalColor.white; // Transfiguration
  if (monthDay(8, 15)) return LiturgicalColor.white; // Assumption
  if (monthDay(11, 1)) return LiturgicalColor.white; // All Saints
  if (monthDay(12, 8)) return LiturgicalColor.white; // Immaculate Conception
  if (monthDay(12, 25)) return LiturgicalColor.white; // Nativity of the Lord
  if (day == christTheKing) return LiturgicalColor.white; // Christ the King

  // White days tied to the movable Easter cycle.
  if (day == easter.subtract(const Duration(days: 3))) {
    return LiturgicalColor.white; // Holy Thursday
  }
  if (day == easter) return LiturgicalColor.white; // Easter Sunday
  if (day.isAfter(easter) &&
      day.isBefore(easter.add(const Duration(days: 49)))) {
    // Easter season through the day before Pentecost.
    return LiturgicalColor.white;
  }
  if (day == easter.add(const Duration(days: 56))) {
    return LiturgicalColor.white; // Trinity Sunday
  }
  if (day == easter.add(const Duration(days: 60))) {
    return LiturgicalColor.white; // Corpus Christi
  }
  if (day == easter.add(const Duration(days: 68))) {
    return LiturgicalColor.white; // Most Sacred Heart of Jesus
  }

  // Christmas season: Dec 25 through the Baptism of the Lord.
  // This also covers the Holy Family and the octave.
  if (day.month == 12 && day.day >= 25) return LiturgicalColor.white;
  if (day.month == 1 && !day.isAfter(baptism)) return LiturgicalColor.white;

  // Red days.
  if (day == easter.subtract(const Duration(days: 7))) {
    return LiturgicalColor.red; // Palm Sunday
  }
  if (day == easter.subtract(const Duration(days: 2))) {
    return LiturgicalColor.red; // Good Friday
  }
  if (day == easter.add(const Duration(days: 49))) {
    return LiturgicalColor.red; // Pentecost Sunday
  }
  if (monthDay(6, 29)) return LiturgicalColor.red; // Saints Peter and Paul
  if (monthDay(9, 14)) return LiturgicalColor.red; // Exaltation of the Cross

  // All Souls.
  if (monthDay(11, 2)) return LiturgicalColor.violet;

  // ---- Priority B: season colors ----

  // Advent: first Sunday of Advent through Dec 24.
  // Gaudete Sunday (3rd Sunday) is rose.
  if (!day.isBefore(advent1) && day.isBefore(DateTime(year, 12, 25))) {
    return day == advent1.add(const Duration(days: 14))
        ? LiturgicalColor.rose
        : LiturgicalColor.violet;
  }

  // Lent: Ash Wednesday through Holy Saturday.
  // Laetare Sunday (4th Sunday) is rose.
  final ashWednesday = easter.subtract(const Duration(days: 46));
  if (!day.isBefore(ashWednesday) && day.isBefore(easter)) {
    return day == easter.subtract(const Duration(days: 21))
        ? LiturgicalColor.rose
        : LiturgicalColor.violet;
  }

  // Everything else is Ordinary Time.
  return LiturgicalColor.green;
}

/// Tint palette for the five liturgical colors, with readable light/dark values.
class LiturgicalTint {
  const LiturgicalTint({required this.light, required this.dark});

  final Color light;
  final Color dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

const Map<LiturgicalColor, LiturgicalTint> liturgicalColorTints = {
  LiturgicalColor.green: LiturgicalTint(
    light: Color(0xFF1B5E20),
    dark: Color(0xFF7BC67E),
  ),
  LiturgicalColor.violet: LiturgicalTint(
    light: Color(0xFF6A1B9A),
    dark: Color(0xFFB388FF),
  ),
  // White is represented by a soft gold so it stays visible on light surfaces.
  LiturgicalColor.white: LiturgicalTint(
    light: Color(0xFF9A7B2F),
    dark: Color(0xFFD4B76A),
  ),
  LiturgicalColor.red: LiturgicalTint(
    light: Color(0xFFB71C1C),
    dark: Color(0xFFFF8A80),
  ),
  LiturgicalColor.rose: LiturgicalTint(
    light: Color(0xFFC2185B),
    dark: Color(0xFFF48FB1),
  ),
};

String liturgicalColorName(LiturgicalColor color, AppLocalizations l10n) {
  switch (color) {
    case LiturgicalColor.green:
      return l10n.liturgicalGreen;
    case LiturgicalColor.violet:
      return l10n.liturgicalViolet;
    case LiturgicalColor.white:
      return l10n.liturgicalWhite;
    case LiturgicalColor.red:
      return l10n.liturgicalRed;
    case LiturgicalColor.rose:
      return l10n.liturgicalRose;
  }
}

/// Standard Gregorian (Anonymous / Meeus) Easter computation.
DateTime _gregorianEaster(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(year, month, day);
}

/// First Sunday of Advent: the 4th Sunday before Dec 25, i.e. 21 days before
/// the Sunday on or before Dec 24.
DateTime _firstSundayOfAdvent(int year) {
  final dec24 = DateTime(year, 12, 24);
  final sundayOnOrBeforeDec24 = dec24.subtract(
    Duration(days: dec24.weekday % 7),
  );
  return sundayOnOrBeforeDec24.subtract(const Duration(days: 21));
}

/// Baptism of the Lord: the Sunday after Jan 6; if Jan 6 is a Sunday, the
/// following Sunday.
DateTime _baptismOfTheLord(int year) {
  final epiphany = DateTime(year, 1, 6);
  final daysUntilSunday = 7 - (epiphany.weekday % 7);
  return epiphany.add(Duration(days: daysUntilSunday));
}
