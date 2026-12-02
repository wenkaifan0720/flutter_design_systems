// ComicApp alone, with no Material in the app: its home and its named routes take Comic's page change, it follows the
// brightness asked for (the device's when none is), an Arabic locale lays out right to left, a text field's selection
// menu has its words, and a dialog and a snack bar work. MaterialApp with ComicHost in its builder still hosts Comic the
// same way.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

// Words as Comic letters them: a title or a button in capitals.
Finder _words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

class _Books extends StatelessWidget {
  const _Books();

  @override
  Widget build(BuildContext context) => ComicScaffold(
    topBar: const ComicAppBar(title: Text('Books')),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ComicButton(
          onPressed: () => Navigator.of(context).pushNamed('/book'),
          child: const Text('Open'),
        ),
        ComicButton(
          onPressed: () => showComicDialog<void>(
            context,
            builder: (context) => ComicDialog(
              title: const Text('Remove it?'),
              message: const Text('It leaves the shelf.'),
              actions: [
                ComicButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Keep'),
                ),
              ],
            ),
          ),
          child: const Text('Remove'),
        ),
        ComicButton(
          onPressed: () => showComicSnackBar(context, 'Saved'),
          child: const Text('Save'),
        ),
        ComicTextField(labelText: 'Title', onChanged: (_) {}),
      ],
    ),
  );
}

Widget _app({Brightness? brightness, Locale? locale}) => ComicApp(
  brightness: brightness,
  locale: locale,
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  routes: {
    '/': (_) => const _Books(),
    '/book': (_) => const ComicScaffold(
      topBar: ComicAppBar(title: Text('Stoner')),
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
  expect(_words('Copy'), findsWidgets);
  expect(_words('Select all'), findsWidgets);
}

void main() {
  testWidgets('the first frame draws the home page, its words loaded at once', (
    tester,
  ) async {
    await tester.pumpWidget(const ComicApp(home: Text('Shelf')));
    expect(find.text('Shelf'), findsOneWidget);
  });

  setUpAll(comicLoadFonts);

  testWidgets("its home and a named route take Comic's page change", (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsNothing);
    expect(
      ModalRoute.of(tester.element(_words('Open').first)),
      isA<ComicPageRoute<dynamic>>(),
    );
    await tester.tap(_words('Open').first);
    await tester.pumpAndSettle();
    expect(
      ModalRoute.of(tester.element(find.text('John Williams'))),
      isA<ComicPageRoute<dynamic>>(),
    );
    expect(tester.takeException(), isNull);
  });

  for (final b in Brightness.values) {
    testWidgets('it draws in ${b.name} when asked, and as the device is', (
      tester,
    ) async {
      Brightness shown() =>
          ComicTheme.of(tester.element(_words('Open').first)).brightness;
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
      Directionality.of(tester.element(_words('Open').first)),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("a text field's selection menu has its words", (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _menuShowsItsWords(tester);
  });

  testWidgets('a dialog and a snack bar work', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(_words('Remove').first);
    await tester.pumpAndSettle();
    expect(_words('Remove it?'), findsWidgets);
    await tester.tap(_words('Keep').first);
    await tester.pumpAndSettle();
    expect(_words('Remove it?'), findsNothing);
    await tester.tap(_words('Save').first);
    await tester.pump();
    expect(_words('Saved'), findsWidgets);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets(
    'MaterialApp with ComicHost in its builder hosts Comic the same way',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ComicHost(child: child!),
          home: const _Books(),
        ),
      );
      await tester.pumpAndSettle();
      await _menuShowsItsWords(tester);
      await tester.tap(_words('Remove').first);
      await tester.pumpAndSettle();
      expect(_words('Remove it?'), findsWidgets);
    },
  );
}
