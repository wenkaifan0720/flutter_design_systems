// A dialog shown with showKeycapDialog whose words are taller than the
// screen scrolls them between its title and its keys: the keys stay on the
// screen and nothing overflows. Shown at rest in a page it takes its words'
// height, as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  setUpAll(keycapLoadFonts);

  testWidgets('long words scroll inside the dialog; the keys stay on screen', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      KeycapApp(
        home: Builder(
          builder: (context) => Center(
            child: KeycapButton(
              onPressed: () => showKeycapDialog<void>(
                context: context,
                builder: (context) => KeycapDialog(
                  title: const Text('Terms'),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < 60; i++) Text('Line $i of the terms'),
                    ],
                  ),
                  actions: [
                    KeycapButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final close = tester.getRect(find.text('Close'));
    expect(close.bottom, lessThanOrEqualTo(600));
    expect(close.top, greaterThanOrEqualTo(0));
    final words = find.ancestor(
      of: find.text('Line 0 of the terms'),
      matching: find.byType(Scrollable),
    );
    expect(words, findsOneWidget);
    await tester.drag(words, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Line 59 of the terms').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Terms'), findsNothing);
  });

  testWidgets('at rest in a page the dialog takes its words\' height', (
    tester,
  ) async {
    await tester.pumpWidget(
      KeycapApp(
        home: SingleChildScrollView(
          child: KeycapDialog(
            title: const Text('Terms'),
            content: Column(
              children: [for (var i = 0; i < 40; i++) Text('Line $i')],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.ancestor(of: find.text('Line 0'), matching: find.byType(Scrollable)),
      findsOneWidget,
    );
  });
}
