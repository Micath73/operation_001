import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/widgets/app_toast.dart';

Widget _host({
  bool dark = false,
  Locale locale = const Locale('en'),
  double textScale = 1,
  String toastMessage = 'Note deleted',
  String undoLabel = 'Undo',
  void Function()? onUndo,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) => Column(
          children: [
            TextButton(
              key: const ValueKey('show-success'),
              onPressed: () => AppToast.success(context, 'Note saved'),
              child: const Text('success'),
            ),
            TextButton(
              key: const ValueKey('show-info'),
              onPressed: () => AppToast.info(context, 'Copied'),
              child: const Text('info'),
            ),
            TextButton(
              key: const ValueKey('open-sheet'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (sheetContext) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Sheet content'),
                      TextButton(
                        key: const ValueKey('show-undo-from-sheet'),
                        onPressed: () => AppToast.undo(
                          sheetContext,
                          toastMessage,
                          onUndo ?? () {},
                          undoLabel: undoLabel,
                        ),
                        child: const Text('show undo'),
                      ),
                    ],
                  ),
                ),
              ),
              child: const Text('open sheet'),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(AppToast.dismiss);
  tearDown(AppToast.dismiss);

  testWidgets('renders above an open bottom sheet and its Undo is tappable', (
    tester,
  ) async {
    var undone = false;
    await tester.pumpWidget(_host(onUndo: () => undone = true));

    await tester.tap(find.byKey(const ValueKey('open-sheet')));
    await tester.pumpAndSettle();
    expect(find.text('Sheet content'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('show-undo-from-sheet')));
    await tester.pumpAndSettle();

    expect(find.text('Note deleted'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-toast-action')));
    await tester.pumpAndSettle();

    expect(undone, isTrue);
    expect(find.text('Sheet content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('showing a new toast replaces the current one', (tester) async {
    await tester.pumpWidget(_host());

    await tester.tap(find.byKey(const ValueKey('show-success')));
    await tester.pumpAndSettle();
    expect(find.text('Note saved'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('show-info')));
    await tester.pumpAndSettle();

    expect(find.text('Note saved'), findsNothing);
    expect(find.text('Copied'), findsOneWidget);
    expect(find.byKey(const ValueKey('app-toast')), findsOneWidget);
  });

  testWidgets('auto-dismisses a toast without an action', (tester) async {
    await tester.pumpWidget(_host());

    await tester.tap(find.byKey(const ValueKey('show-success')));
    await tester.pumpAndSettle();
    expect(find.text('Note saved'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Note saved'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps an action toast for four seconds', (tester) async {
    await tester.pumpWidget(_host());

    await tester.tap(find.byKey(const ValueKey('open-sheet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('show-undo-from-sheet')));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Note deleted'), findsNothing);
  });

  testWidgets('Amharic dark mode at 160% scales without overflow', (
    tester,
  ) async {
    const message = 'ማስታወሻ ተሰርዟል እና ከዚህ ትምህርት ማስታወሻዎች ተወግዷል';
    await tester.pumpWidget(
      _host(
        dark: true,
        locale: const Locale('am'),
        textScale: 1.6,
        toastMessage: message,
        undoLabel: 'ቀልብስ',
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open-sheet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('show-undo-from-sheet')));
    await tester.pumpAndSettle();

    expect(find.text(message), findsOneWidget);
    expect(find.text('ቀልብስ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
