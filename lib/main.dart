import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';// Auto-generated localizations class
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:operation_001/pages/bible.dart';
import 'package:operation_001/pages/home.dart';
import 'package:operation_001/pages/mass.dart';
import 'package:operation_001/pages/more.dart';
import 'package:operation_001/controllers/saint_of_the_day_controller.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/controllers/bible_navigation_controller.dart';
import 'package:operation_001/route_observer.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/services/notification_service.dart';
import 'package:operation_001/screens/devotions_screen.dart';

// Global notifier for dynamic theme switching across all screens
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LanguageController.instance.initLanguage(); // Initialize saved language preference
  await SaintOfTheDayController.instance.initialize();

  // Initialize Notification Service
  await NotificationService.instance.initialize(
    onNotificationTap: (String? prayerTitle) {
      if (prayerTitle != null && prayerTitle.isNotEmpty) {
        // Deep-link routing logic to open AngelusScreen, ChapletScreen, or RosaryDetailScreen
      }
    },
  );

  runApp(const CatholicApp());
}

class CatholicApp extends StatelessWidget {
  const CatholicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return ListenableBuilder(
          listenable: LanguageController.instance,
          builder: (context, _) {
            final langCtrl = LanguageController.instance;

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Catholic Devotional Hub',
              locale: langCtrl.currentLocale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate, // Generated custom translations delegate
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              navigatorObservers: [appRouteObserver],
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: currentMode,
              home: const Home(),
            );
          },
        );
      },
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;
  int _massInitialTab = 0; // Tracks whether to open Daily Readings (0) or Order of Mass (1)

  // Key to communicate directly with UserHome state
  final GlobalKey<UserHomeState> _homeKey = GlobalKey<UserHomeState>();

  @override
  void initState() {
    super.initState();
    BibleNavigationController.instance.addListener(_onBibleNavigation);
  }

  @override
  void dispose() {
    BibleNavigationController.instance.removeListener(_onBibleNavigation);
    super.dispose();
  }

  /// Any "Open verse" request also selects the Bible bottom tab.
  void _onBibleNavigation() {
    if (!mounted) return;
    setState(() => _selectedIndex = 1);
  }

  void _switchTab(int tabIndex, {int innerMassTab = 0}) {
    setState(() {
      _selectedIndex = tabIndex;
      if (tabIndex == 2) {
        _massInitialTab = innerMassTab;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final pages = [
      UserHome(
        key: _homeKey,
        isDarkMode: isDark,
        onThemeChanged: (bool dark) {
          // Dynamically updates the global themeNotifier across the entire app
          themeNotifier.value = dark ? ThemeMode.dark : ThemeMode.light;
        },
      ),
      const UserBible(),
      UserMass(
        key: ValueKey(_massInitialTab), // Rebuilds when switching directly between Mass sub-tabs
        initialTabIndex: _massInitialTab,
      ),
      const DevotionsScreen(),
      const UserMore(),
    ];

    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8),
            child: GNav(
              rippleColor: theme.colorScheme.primary.withValues(alpha: 0.15),
              hoverColor: theme.colorScheme.primary.withValues(alpha: 0.08),
              gap: 6,
              activeColor: theme.colorScheme.primary,
              iconSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: theme.colorScheme.primaryContainer,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              tabs: [
                GButton(
                  icon: Icons.home_rounded,
                  text: loc.home,
                ),
                GButton(
                  icon: Icons.menu_book_rounded,
                  text: loc.bible,
                ),
                GButton(
                  icon: Icons.church_rounded,
                  text: loc.mass,
                ),
                GButton(
                  icon: Icons.volunteer_activism_rounded,
                  text: loc.devotions,
                ),
                GButton(
                  icon: Icons.more_horiz_rounded,
                  text: loc.more,
                ),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: (index) {
                // Regular bottom bar tap defaults Mass screen to Daily Readings (0)
                _switchTab(index, innerMassTab: 0);
              },
            ),
          ),
        ),
      ),
    );
  }
}