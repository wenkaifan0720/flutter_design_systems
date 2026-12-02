// MinimalApp alone, with no Material in the app's code: its routes take
// Minimal's page change, its brightness follows the platform unless pinned, a
// right-to-left locale reads right to left, a text field's menu has its
// words, and a dialog and a toast work. The MaterialApp + MinimalHost path
// still gives a field's menu its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:minimal_ui/minimal_ui.dart';

Future<void> _expectMenuWords(WidgetTester tester) async {
  await tester.tap(find.byType(EditableText));
  await tester.pump();
  tester.state<EditableTextState>(find.byType(EditableText)).showToolbar();
  await tester.pumpAndSettle();
  expect(find.text('Select all'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('a pushed route is a MinimalPageRoute, named or not', (
    tester,
  ) async {
    Route<dynamic>? home, book;
    await tester.pumpWidget(
      MinimalApp(
        routes: {
          '/book': (context) {
            book = ModalRoute.of(context);
            return const Text('Book');
          },
        },
        home: Builder(
          builder: (context) {
            home = ModalRoute.of(context);
            return MinimalButton(
              onPressed: () => Navigator.of(context).pushNamed('/book'),
              child: const Text('Open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Book'), findsOneWidget);
    expect(home, isA<MinimalPageRoute<dynamic>>());
    expect(book, isA<MinimalPageRoute<dynamic>>());
  });

  testWidgets('brightness follows the platform unless pinned', (tester) async {
    MinimalThemeData? seen;
    Widget app(Brightness? brightness) => MinimalApp(
      brightness: brightness,
      home: Builder(
        builder: (context) {
          seen = MinimalTheme.of(context);
          return const SizedBox();
        },
      ),
    );
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(app(null));
    await tester.pumpAndSettle();
    expect(seen!.brightness, Brightness.dark);
    await tester.pumpWidget(app(Brightness.light));
    await tester.pumpAndSettle();
    expect(seen!.brightness, Brightness.light);
  });

  testWidgets('a right-to-left locale reads right to left', (tester) async {
    TextDirection? direction;
    await tester.pumpWidget(
      MinimalApp(
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            direction = Directionality.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(direction, TextDirection.rtl);
  });

  testWidgets("a text field's menu has its words", (tester) async {
    final controller = TextEditingController(text: 'Middlemarch');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MinimalApp(
        home: Center(
          child: MinimalTextField(labelText: 'Title', controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _expectMenuWords(tester);
  });

  testWidgets('a dialog answers and a toast shows', (tester) async {
    bool? answer;
    await tester.pumpWidget(
      MinimalApp(
        home: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MinimalButton(
                onPressed: () async {
                  answer = await showMinimalDialog<bool>(
                    context,
                    builder: (context) => const MinimalDialog(
                      title: Text('Archive the book?'),
                      confirmLabel: Text('Archive'),
                      cancelLabel: Text('Keep'),
                    ),
                  );
                },
                child: const Text('Ask'),
              ),
              MinimalButton(
                onPressed: () => showMinimalSnackBar(context, 'Archived'),
                child: const Text('Toast'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
    await tester.tap(find.text('Toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Archived'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets(
    "under MaterialApp and MinimalHost a field's menu has its words",
    (tester) async {
      final controller = TextEditingController(text: 'Middlemarch');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MinimalHost(child: child!),
          home: Center(
            child: MinimalTextField(labelText: 'Title', controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _expectMenuWords(tester);
    },
  );
}
