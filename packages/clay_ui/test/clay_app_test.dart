// ClayApp alone, with no Material in the app: its home and its named routes take
// Clay's page change, it follows the brightness asked for (the device's when
// none is), an Arabic locale lays out right to left, a text field's selection
// menu has its words, and a dialog and a toast work. MaterialApp with
// ClayHost in its builder still hosts Clay the same way.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

class _Books extends StatelessWidget {
  const _Books();

  @override
  Widget build(BuildContext context) => ClayScreen(
    topBar: const ClayTopBar(title: Text('Books')),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClayButton(
          onPressed: () => Navigator.of(context).pushNamed('/book'),
          child: const Text('Open'),
        ),
        ClayButton(
          onPressed: () => showClayDialog<void>(
            context: context,
            builder: (context) => ClayDialog(
              title: const Text('Remove it?'),
              content: const Text('It leaves the shelf.'),
              actions: [
                ClayDialogAction(
                  label: const Text('Keep'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          child: const Text('Remove'),
        ),
        ClayButton(
          onPressed: () => showClayToast(context, 'Saved'),
          child: const Text('Save'),
        ),
        ClayTextField(labelText: 'Title', onChanged: (_) {}),
      ],
    ),
  );
}

Widget _app({Brightness? brightness, Locale? locale}) => ClayApp(
  brightness: brightness,
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  routes: {
    '/': (_) => const _Books(),
    '/book': (_) => const ClayScreen(
      topBar: ClayTopBar(title: Text('Stoner')),
      body: Text('John Williams'),
    ),
  },
);

Future<void> _menuShowsItsWords(WidgetTester tester) async {
  final field = find.byType(EditableText);
  await tester.enterText(field, 'Stoner by John Williams');
  await tester.pumpAndSettle();
  await tester.longPressAt(tester.getTopLeft(field) + const Offset(8, 8));
  await tester.pumpAndSettle();
  expect(find.text('Copy'), findsOneWidget);
  expect(find.text('Select all'), findsOneWidget);
}

void main() {
  setUpAll(clayLoadFonts);

  testWidgets('its home and a named route take Clay\'s page change', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.text('Open'))),
      isA<ClayPageRoute<dynamic>>(),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      ModalRoute.of(tester.element(find.text('John Williams'))),
      isA<ClayPageRoute<dynamic>>(),
    );
    expect(tester.takeException(), isNull);
  });

  for (final b in Brightness.values) {
    testWidgets('it draws in ${b.name} when asked, and as the device is', (
      tester,
    ) async {
      Brightness shown() =>
          ClayTheme.of(tester.element(find.text('Open'))).colors.brightness;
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
    'MaterialApp with ClayHost in its builder hosts Clay the same way',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ClayHost(child: child!),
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
