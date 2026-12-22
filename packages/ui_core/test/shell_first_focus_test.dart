// Where the focus is as a shell opens, and where the first Tab goes: a
// navigator in the shell (each branch's, or one of the app's own in the
// body) takes no focus for its first page, so the first Tab goes in reading
// order from the top of the page, the navigation and the body each taken
// whole; a page pushed on it later takes the focus.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const List<RawNavigationDestination> _destinations = [
  RawNavigationDestination(label: 'Books', icon: Icon(IconData(0xe318))),
  RawNavigationDestination(label: 'Shelves', icon: Icon(IconData(0xe158))),
];

Widget _destination(
  BuildContext context,
  RawNavigationDestination destination,
  RawDestinationDetails details,
) => SizedBox(height: 48, child: Center(child: Text(destination.label)));

Widget _navigation(BuildContext context, RawNavigationDetails details) =>
    switch (details.mode) {
      RawNavigationMode.bar => SizedBox(
        height: 64,
        child: Row(
          children: [for (final d in details.destinations) Expanded(child: d)],
        ),
      ),
      _ => SizedBox(width: 240, child: Column(children: details.destinations)),
    };

// A key whose focus node is labelled [label].
class _Key extends StatefulWidget {
  const _Key(this.label, {this.autofocus = false});

  final String label;
  final bool autofocus;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  late final FocusNode _node = FocusNode(debugLabel: widget.label);

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawButton(
    focusNode: _node,
    autofocus: widget.autofocus,
    onPressed: () {},
    builder: (context, states, _) => Text(widget.label),
  );
}

Widget _page(String name) =>
    Column(mainAxisSize: MainAxisSize.min, children: [_Key('$name key')]);

enum _Body { navigator, branches }

// A shell whose body is a navigator of the app's own ([_Body.navigator]) or
// its branches, [navigator] the selected one's.
Widget _shell(
  _Body body,
  GlobalKey<NavigatorState> navigator, {
  RawNavigationBuilder navigation = _navigation,
}) => switch (body) {
  _Body.navigator => RawAdaptiveShell(
    destinations: _destinations,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    destinationBuilder: _destination,
    navigationBuilder: navigation,
    body: Navigator(
      key: navigator,
      onGenerateInitialRoutes: (navigator, name) => [
        PageRouteBuilder<void>(pageBuilder: (context, _, _) => _page('Books')),
      ],
    ),
  ),
  _Body.branches => RawAdaptiveShell.branches(
    destinations: _destinations,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    destinationBuilder: _destination,
    navigationBuilder: navigation,
    navigatorKeys: [navigator, GlobalKey<NavigatorState>()],
    branches: [for (final d in _destinations) (context) => _page(d.label)],
  ),
};

Future<void> _size(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

String? get _focused => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  for (final body in _Body.values) {
    for (final width in [1440.0, 390.0]) {
      testWidgets('${body.name} at $width: the shell takes no focus as it '
          'opens under a page\'s key; the first Tab goes to that key', (
        tester,
      ) async {
        await _size(tester, width);
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          harness(
            Column(
              children: [
                const _Key('Page key'),
                Expanded(child: _shell(body, navigator)),
              ],
            ),
          ),
        );
        expect(
          FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<RawAdaptiveShell>(),
          isNull,
          reason: 'the focus stays on the page round the shell',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        expect(_focused, 'Page key');
      });
    }

    testWidgets('${body.name} at 1440, the whole page: the first Tab goes to '
        'the sidebar\'s first destination', (tester) async {
      await _size(tester, 1440);
      await tester.pumpWidget(
        harness(_shell(body, GlobalKey<NavigatorState>())),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(
        FocusManager.instance.primaryFocus!.rect.contains(
          tester.getCenter(find.text('Books')),
        ),
        isTrue,
        reason: 'not the body, after the navigation',
      );
    });

    testWidgets('${body.name} at 1440: Tab goes down the sidebar in reading '
        'order, a key under its brand set in from the places first, then into '
        'the page', (tester) async {
      await _size(tester, 1440);
      await tester.pumpWidget(
        harness(
          _shell(
            body,
            GlobalKey<NavigatorState>(),
            navigation: (context, details) => SizedBox(
              width: 240,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A brand above it, as an app's name.
                  const SizedBox(height: 40, child: Text('Shelf')),
                  const Padding(
                    padding: EdgeInsetsDirectional.only(start: 12),
                    child: _Key('New'),
                  ),
                  ...details.destinations,
                  const Spacer(),
                  const _Key('Account'),
                ],
              ),
            ),
          ),
        ),
      );
      final order = <String?>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        order.add(_focused);
      }
      expect(order, ['New', 'RawAdaptiveShell 0', 'Account', 'Books key']);
    });

    testWidgets('${body.name} at 390: a page pushed on the shell\'s navigator '
        'takes the focus, and Tab goes on inside it', (tester) async {
      await _size(tester, 390);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(harness(_shell(body, navigator)));
      navigator.currentState!
          .push(
            PageRouteBuilder<void>(
              pageBuilder: (context, _, _) => _page('Detail'),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      final detail = find.text('Detail key');
      expect(
        FocusScope.of(tester.element(detail)).hasFocus,
        isTrue,
        reason: 'the pushed page holds the focus',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focused, 'Detail key');
    });
  }

  testWidgets('a control in the first page that asks for the focus '
      '(autofocus) keeps it', (tester) async {
    await _size(tester, 1440);
    await tester.pumpWidget(
      harness(
        RawAdaptiveShell.branches(
          destinations: _destinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinationBuilder: _destination,
          navigationBuilder: _navigation,
          branches: [
            for (final d in _destinations)
              (context) => _Key('${d.label} search', autofocus: true),
          ],
        ),
      ),
    );
    expect(_focused, 'Books search');
  });
}
