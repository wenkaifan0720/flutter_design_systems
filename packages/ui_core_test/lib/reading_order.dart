/// A test for the order in which a screen reader reads a page and its app bar.
///
/// ```dart
/// testBarReadFirst(
///   app: (home) => PlannerApp(home: home),
///   page: (title, actions, body) => PlannerPage(
///     topBar: PlannerTopBar(title: Text(title), actions: actions),
///     body: body,
///   ),
/// );
/// ```
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a screen reader reads the title and the buttons of an app bar
/// before the page, on a phone, a tablet and a computer.
///
/// [app] puts a home page in the design system's app. [page] builds a page with
/// `title` and `actions` in its app bar. Its `body` is taller than the window
/// and doesn't scroll by itself.
///
/// Without an order of their own, Flutter reads the parts of a page by where
/// they are. An app bar that lies over a page that scrolls is then read after
/// the page in a wide window. A [Semantics] with `container: true` round the
/// app bar cures that.
void testBarReadFirst({
  required Widget Function(Widget home) app,
  required Widget Function(String title, List<Widget> actions, Widget body)
  page,
}) {
  for (final (name, window, platform) in [
    ('a phone', const Size(402, 874), TargetPlatform.iOS),
    ('a tablet', const Size(834, 1194), TargetPlatform.iOS),
    ('a computer', const Size(1440, 900), TargetPlatform.macOS),
  ]) {
    testWidgets('a screen reader reads the app bar before the page on $name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          page(
            _title,
            [for (final name in _actions) _Action(name)],
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 1; i <= _rows; i++)
                  Semantics(
                    container: true,
                    child: SizedBox(height: 80, child: Text('Row $i')),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      // A design system may write a title in capitals.
      final all = [
        _title,
        ..._actions,
        for (var i = 1; i <= _rows; i++) 'Row $i',
      ];
      final read = <String>[
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          ...all.where((name) => _says(node, name)),
      ];
      for (final name in [_title, ..._actions, 'Row 1', 'Row 2']) {
        expect(read, contains(name), reason: 'A screen reader finds no $name.');
      }
      final bar = read.where((name) => !name.startsWith('Row')).toList();
      final body = read.where((name) => name.startsWith('Row')).toList();
      expect(
        read,
        [...bar, ...body],
        reason:
            'A screen reader comes to the page before it has read the app bar.',
      );
      semantics.dispose();
    }, variant: TargetPlatformVariant.only(platform));
  }
}

const _title = 'Trips';
const _actions = ['Find', 'Add'];
const _rows = 30;

bool _says(SemanticsNode node, String name) =>
    node.label.toLowerCase().split('\n').contains(name.toLowerCase());

class _Action extends StatelessWidget {
  const _Action(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: name,
    onTap: () {},
    child: const SizedBox.square(dimension: 28),
  );
}
