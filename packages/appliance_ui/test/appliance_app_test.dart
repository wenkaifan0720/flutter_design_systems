// ApplianceApp alone, with no Material in the app: its home and its named routes take
// Appliance's page change, it follows the brightness asked for (the device's when
// none is), an Arabic locale lays out right to left, a text field's selection
// menu has its words, and a dialog and a toast work. MaterialApp with
// ApplianceHost in its builder still hosts Appliance the same way.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

class _Books extends StatelessWidget {
  const _Books();

  @override
  Widget build(BuildContext context) => ApplianceScreen(
    topBar: const ApplianceAppBar(title: Text('Books')),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceButton(
          onPressed: () => Navigator.of(context).pushNamed('/book'),
          child: const Text('Open'),
        ),
        ApplianceButton(
          onPressed: () => showApplianceDialog<void>(
            context: context,
            builder: (context) => ApplianceDialog(
              title: const Text('Remove it?'),
              content: const Text('It leaves the shelf.'),
              actions: [
                ApplianceButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Keep'),
                ),
              ],
            ),
          ),
          child: const Text('Remove'),
        ),
        ApplianceButton(
          onPressed: () => showApplianceToast(context, 'Saved'),
          child: const Text('Save'),
        ),
        ApplianceTextField(labelText: 'Title', onChanged: (_) {}),
      ],
    ),
  );
}

Widget _app({Brightness? brightness, Locale? locale}) => ApplianceApp(
  brightness: brightness,
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  routes: {
    '/': (_) => const _Books(),
    '/book': (_) => const ApplianceScreen(
      topBar: ApplianceAppBar(title: Text('Stoner')),
      body: Text('John Williams'),
    ),
  },
);

Future<void> _menuShowsItsWords(WidgetTester tester) async {
  final field = find.byType(EditableText);
  await tester.enterText(field, 'Stoner by John Williams');
  await tester.pump();
  // On the first word: a long press past the words' end puts the caret
  // there, as Android does, with no word chosen to copy.
  await tester.longPressAt(
    tester.getTopLeft(field) + Offset(12, tester.getSize(field).height / 2),
  );
  await tester.pumpAndSettle();
  expect(find.text('Copy'), findsOneWidget);
  expect(find.text('Select all'), findsOneWidget);
}

void main() {
  setUpAll(applianceLoadFonts);

  testWidgets('its home and a named route take Appliance\'s page change', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.text('Open'))),
      isA<AppliancePageRoute<dynamic>>(),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      ModalRoute.of(tester.element(find.text('John Williams'))),
      isA<AppliancePageRoute<dynamic>>(),
    );
    expect(tester.takeException(), isNull);
  });

  for (final b in Brightness.values) {
    testWidgets('it draws in ${b.name} when asked, and as the device is', (
      tester,
    ) async {
      Brightness shown() =>
          ApplianceTheme.of(tester.element(find.text('Open')))
              .colors
              .brightness;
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
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove it?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.text('Remove it?'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets(
    'MaterialApp with ApplianceHost in its builder hosts Appliance the same way',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ApplianceHost(child: child!),
          home: const _Books(),
        ),
      );
      await tester.pumpAndSettle();
      await _menuShowsItsWords(tester);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove it?'), findsOneWidget);
    },
  );
}
