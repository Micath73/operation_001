# OPERATION_001 (Ethiopian Catholic Devotional App) — AI Agent Context

## 1. Project Overview
**OPERATION_001** (internally referenced as *Rebi*) is a bilingual (English & Amharic) Catholic devotional, liturgical, and spiritual companion mobile application built with **Flutter**. Designed specifically for the Ethiopian Catholic faithful, it provides complete liturgical texts, daily Mass readings, novenas, and interactive prayer utilities with an offline-first mindset.

---

## 2. Visual Identity & Design System
* **Theme Palette:** Standardized around **Marian Blue** (`marianBlueLight`), **Sacramental Cream** (light surfaces), and deep dark mode tokens.
* **Color Token Rules (CRITICAL):** 
  * Never use hardcoded color hexes (such as legacy gold hexes). 
  * Always bind UI components to `Theme.of(context).colorScheme` (`primary`, `secondary`, `surface`, `surfaceContainerHigh`, `onSurface`, `onSurfaceVariant`).
* **Typography:** Uses classic serif styling (`Georgia`) for liturgical headers and high-readability fonts supporting both Latin and Ge'ez (Amharic) scripts.

---

## 3. Architecture & State Management
* **Framework:** Flutter (Dart).
* **Localization (`l10n`):**
  * Uses standard Flutter `AppLocalizations` (`package:operation_001/l10n/app_localizations.dart`) for static UI labels.
  * Uses a singleton `LanguageController.instance.isAmharic` (`package:operation_001/controllers/language_controller.dart`) to dynamically toggle bilingual liturgical content maps (`isAmharic ? "Amharic Text" : "English Text"`).
* **Data & Storage Pattern:**
  * Structured liturgical texts (such as the Order of Mass) are stored locally as strongly-typed Dart `List<Map<String, dynamic>>` structures to maintain zero-latency offline access and minimal binary bloat.
  * **Type-Safety Rule:** In liturgical dialogue/rubric data maps, `"rubric"` items omit the `"role"` key, whereas `"dialogue"` items include `"role"`. Always parse `"role"` safely as nullable (`line["role"] as String?`) to prevent `type 'Null' is not a subtype of type 'String'` runtime crashes.

---

## 4. Key Files & Directory Structure
* `lib/mass.dart` — Houses `UserMass` (with tabs for *Daily Readings* and *Order of Mass*) and `OrderDetailScreen`. Contains the complete bilingual liturgical sequence (Introductory Rites, Liturgy of the Word, Liturgy of the Eucharist, Concluding Rites).
* `lib/daily_readings_screen.dart` — Full reader for daily liturgy, Gospel quick-jump, and liturgical calendar view.
* `lib/controllers/language_controller.dart` — Global singleton managing the active English/Amharic toggle state.
* `lib/l10n/app_localizations.dart` — Generated localization strings.
* `lib/prayer_categories.dart` & `NovenaPrayerDetailScreen` — Refactored prayer category views aligned with global theme tokens.

---

## 5. Completed Milestones
1. **Holy Mass Liturgy (`mass.dart`):** Implemented and localized sections 1–32 and concluding rites (140–146) with bilingual Amharic/English support.
2. **Liturgy of the Eucharist Restructuring:** Organized sequentially from Preparation of Altar/Gifts (21–22), Offertory prayers (23–28.5), Preface Dialogue & Sanctus (29–31), through Eucharistic Prayers I–IV (32).
3. **Bug Fixes:** Eliminated `null` to `String` type-cast exceptions in `mass.dart` by properly structuring section maps and safely handling optional `role` keys on rubrics.
4. **Theme Refactoring:** Purged hardcoded gold hex values across `prayer_categories.dart` and `NovenaPrayerDetailScreen` in favor of `colorScheme` tokens.

---

## 6. Active Tasks & Roadmap (Next Steps for Agent)

### Phase 1: Deprecate & Purge "Journey" Section
* **Goal:** Completely remove the legacy onboarding/catechesis "Journey" feature from the bottom navigation bar and codebase.
* **Action Items:**
  1. Scan the workspace for all files, classes, routes, assets, and imports tied to `Journey`.
  2. Delete Journey-specific screen/controller files and strip unused imports.
  3. Remove the Journey tab item from the primary bottom navigation bar.

### Phase 2: Interactive Spiritual Utilities (Replacing Journey)
* **Goal:** Introduce high-retention, daily-use devotional tools in place of the removed tab.
* **Action Items:**
  1. **Interactive Stations of the Cross:** Build a bilingual (Amharic/English), step-by-step interactive Stations of the Cross experience.
  2. **Patron Saint Lifehacks & Guides:** Build a structured, searchable directory of Patron Saints categorized by real-life situations/intentions with practical guidance and testimonies.

### Phase 3: Gathering Mode & Custom Prayer Bundling
* **Goal:** Fulfill congregational/event usage requirements (enabling priests/leaders to direct a group to a specific prayer simultaneously).
* **Technical Constraint (IMPORTANT):** Do **not** add heavy in-app camera QR scanner plugins (to avoid Gradle/permission friction and binary bloat).
* **Action Items:**
  1. **OS-Level Deep Linking:** Implement URL scheme / Universal Link routing (e.g., `app://prayer/<id>`) so users can scan a projected QR code using their phone's native OS camera and jump straight to the target prayer.
  2. **Gathering Bundles & Custom Playlists:** Allow users to group prayers into custom routines/playlists and share them easily (e.g., via Telegram text formatting or deep links).