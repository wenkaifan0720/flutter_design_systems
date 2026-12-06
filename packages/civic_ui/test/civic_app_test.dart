// CivicApp alone, with no Material in the app: its home and its named routes
// take Civic's page change, it follows the brightness asked for (the
// device's when none is), an Arabic locale lays out right to left, a text
// field's selection menu has its words, and a dialog and a toast work.
// MaterialApp with CivicHost in its builder still hosts Civic the same way.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

class _Permits extends StatelessWidget {
  const _Permits();

  @override
  Widget build(BuildContext context) => CivicScreen(
    topBar: const CivicTopBar(title: Text('Permits')),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CivicButton(
          onPressed: () => Navigator.of(context).pushNamed('/permit'),
          child: const Text('Open'),
        ),
        CivicButton.secondary(
          onPressed: () => showCivicDialog<void>(
            context: context,
            builder: (context) => CivicDialog(
              title: const Text('Withdraw it?'),
              content: const Text('The application is closed.'),
              actions: [
                CivicButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Keep it'),
                ),
              ],
            ),
          ),
          child: const Text('Withdraw'),
        ),
        CivicButton.secondary(
          onPressed: () => CivicToast.show(context, 'Saved'),
          child: const Text('Save'),
        ),
        CivicTextField(labelText: 'Reference', onChanged: (_) {}),
      ],
    ),
  );
}

Widget _app({Brightness? brightness, Locale? locale}) => CivicApp(
  brightness: brightness,
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  routes: {
    '/': (_) => const _Permits(),
    '/permit': (_) => const CivicScreen(
      topBar: CivicTopBar(title: Text('Resident parking')),
      body: Text('Zone A: Old Town'),
    ),
  },
);

Future<void> _menuShowsItsWords(WidgetTester tester) async {
  final field = find.byType(EditableText);
  await tester.enterText(field, 'PKG-2026-0412 for Zone A');
  await tester.pumpAndSettle();
  await tester.longPressAt(tester.getTopLeft(field) + const Offset(8, 8));
  await tester.pumpAndSettle();
  expect(find.text('Copy'), findsOneWidget);
  expect(find.text('Select all'), findsOneWidget);
}

void main() {
  setUpAll(civicLoadFonts);

  testWidgets("its home and a named route take Civic's page change", (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.text('Open'))),
      isA<CivicPageRoute<dynamic>>(),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      ModalRoute.of(tester.element(find.text('Zone A: Old Town'))),
      isA<CivicPageRoute<dynamic>>(),
    );
    expect(tester.takeException(), isNull);
  });

  for (final b in Brightness.values) {
    testWidgets('it draws in ${b.name} when asked, and as the device is', (
      tester,
    ) async {
      Brightness shown() =>
          CivicTheme.of(tester.element(find.text('Open'))).brightness;
      await tester.pumpWidget(_app(brightness: b));
      await tester.pumpAndSettle();
      expect(shown(), b);
      tester.platformDispatcher.platformBrightnessTestValue = b;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(shown(), b);
    });
  }

  testWidgets('a palette given colours the app, by day and by night', (
    tester,
  ) async {
    const own = RawNamedPalette(
      id: 'harbour',
      label: 'Harbour',
      swatches: [Color(0xFF00586A)],
      darkSwatches: [Color(0xFF66C8DA)],
    );
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        CivicApp(brightness: b, palette: own, home: const _Permits()),
      );
      await tester.pumpAndSettle();
      expect(
        CivicTheme.of(tester.element(find.text('Open'))).action,
        own.swatchesFor(b).first,
      );
    }
  });

  testWidgets('an Arabic app reads right to left', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('Open'))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("a text field's selection menu has its words", (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _menuShowsItsWords(tester);
  });

  testWidgets('a dialog and a toast work', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw it?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw it?'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    // A plain word stays at least 4 seconds, then goes.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets(
    'MaterialApp with CivicHost in its builder hosts Civic the same way',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => CivicHost(child: child!),
          home: const _Permits(),
        ),
      );
      await tester.pumpAndSettle();
      await _menuShowsItsWords(tester);
      await tester.tap(find.text('Withdraw'));
      await tester.pumpAndSettle();
      expect(find.text('Withdraw it?'), findsOneWidget);
    },
  );

  testWidgets("a colour picker's value and onChanged work as other "
      "controls' do", (tester) async {
    var colour = const Color(0xFF0F4C81);
    await tester.pumpWidget(
      CivicApp(
        home: CivicScreen(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: CivicColorPicker(
                labelText: 'Badge colour',
                value: colour,
                onChanged: (c) => setState(() => colour = c),
                showCustom: false,
                swatches: const [
                  CivicColorSwatch(Color(0xFF0F4C81), 'Harbour blue'),
                  CivicColorSwatch(Color(0xFF0B6136), 'Park green'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Park green'));
    await tester.pumpAndSettle();
    expect(colour, const Color(0xFF0B6136));
    expect(tester.takeException(), isNull);
  });
}
