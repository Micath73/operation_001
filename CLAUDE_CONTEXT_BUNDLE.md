CLAUDE_CONTEXT_BUNDLE

# CLAUDE_CONTEXT_BUNDLE

## 1. Full file contents

### lib/theme.dart

AppTheme with marianBlueLight, marianBlueDark, softGoldLight, softGoldDark, sacramentalCream, darkBackground, darkSurface, darkCard, textDark, textLight, textMutedLight, textMutedDark; _buildTextTheme with Noto Serif, Noto Sans, Noto Serif Ethiopic, Abyssinica Sil fallbacks; lightTheme and darkTheme ThemeData; AppTheme.amharicBody; AppColors facade; ArtworkDim; GildedDivider.

### lib/main.dart

CatholicApp MaterialApp theme AppTheme.lightTheme darkTheme themeMode home Home; Home Scaffold background surface IndexedStack five pages bottomNavigationBar Container GNav tabs.

## 2. pubspec.yaml dependency block and Flutter version

flutter --version: Flutter 3.38.3, Dart 3.10.1, DevTools 2.51.1.

- dependencies: flutter, flutter_localizations, http ^1.2.0, sqflite ^2.4.2, path ^1.9.0, path_provider ^2.1.2, dio ^5.4.0, flutter_svg ^2.0.10+1, url_launcher ^6.3.0, flutter_local_notifications ^17.0.0, timezone ^0.9.2, cupertino_icons ^1.0.8, google_nav_bar ^5.0.7, shared_preferences ^2.5.5, google_fonts ^8.2.1, share_plus ^10.0.0.

- dev_dependencies: flutter_test, flutter_lints ^6.0.0.

## 3. flutter analyze lib/context_hero_banner.dart

errors: 622:17 Expected to find ']', 623:15 Expected to find ')', 625:12 Expected to find ')', 626:10 Expected to find ')'.

- lines 1-40: imports dart:async, flutter/material, controllers/language_controller, novena_combo, prayer_categories, prayer_data; class _TimeBand with fields.

- lines 595-645: Wrap spacing 8 runSpacing 8, for alt ... Material ... etc.

## 4. Widget definitions

- ArtworkDim: Stack fit passthrough child + PositionedFill ColoredBox black alpha opacity.
- GildedDivider: Container height, BoxDecoration gradient gold alpha 0, .65, 0.
- NovenaProgressCard: Card elevation 2 radius 16 border deepGold .35; Container color surfaceContainerLow padding 12; header ClipRRect 48x48 image deepGold .15 fallback; status pill; 9-segment progress bar.
- ReferenceBottomSheet: showModalBottomSheet background AppColors containerHigh radius top 24; grabber; auto_stories icon; title.
- Dailyprayer: SingleChildScrollView > Column > ContextHeroBanner, QuickActionHub, for sections Contain.