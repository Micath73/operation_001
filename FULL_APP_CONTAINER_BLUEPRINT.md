FULL_APP

# FULL_APP_CONTAINER_BLUEPRINT

App: operation_001. Flutter Catholic devotional hub.

- Purpose: single-source context for external AI (Claude) so it can reason about, modify, or extend the app without re-reading the whole codebase.

## 1. Project and Feature Inventory

### 1.1 Project snapshot

- Framework: Flutter Material 3.

- State management: ValueNotifier ThemeMode; ListenableBuilder LanguageController; tickers; RouteAware.

- Theming: AppTheme lib theme.dart plus AppColors facade ArtworkDim GildedDivider.

- Fonts: google_fonts Noto Serif Noto Sans Noto Serif Ethiopic Abyssinica Sil.

- Bottom nav: google_nav_bar GNav GButton.

- I18n: Custom generated AppLocalizations plus Am En variants; language controller EN AM.

- Persistence: SQLite DatabaseHelper BibleDatabaseHelper ReadingsDatabaseHelper ReadingsService; SharedPreferences PrayerTracker quote favorites.

- Notifications: NotificationService.

- Domain: Catholic prayers novenas nine days devotions saints lessons catechism readings quotes.

## 2. Complete Container and Surface Catalog

### 2.1 App shell and navigation

- lib main.dart Home scaffold background surface.

- Home tab UserHome: SliverAppBar background primary pinned stretch expandedHeight height times point four.

- Home tab UserHome: FlexibleSpaceBar background Stack AnimatedSwitcher ArtworkDim scrim gradient.

- Home tab UserHome: TabBar two tabs label onImage unselected onImage seventy percent indicator gold decorative.

- Daily prayer ContextHeroBanner right side shade PositionedFill DecoratedBox LinearGradient begin center left end center right.

- Daily prayer ContextHeroBanner circular ornament Positioned right minus forty top minus forty circle secondary alpha point one zero.

- Daily prayer ContextHeroBanner ring ornament Positioned right ten top minus ten circle border onPrimary point one two.

- Daily prayer Contain category container Padding horizontal twenty vertical six Material transparent radius twenty ClipRRect radius twenty Container padding fourteen color surfaceContainerLow radius twenty border outlineVariant.

- Daily prayer ContextHeroBanner content Padding EdgeInsets all twenty child Column crossAxisAlignment start children Row Icon moment icon color onPrimary.

- Novena progress card Card elevation two radius sixteen border deepGold point three five width one.

- Overlay ReferenceBottomSheet showModalBottomSheet background AppColors containerHigh radius vertical top twenty four.