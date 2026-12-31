// Beside the sidebar too, Tab goes through a long page to its end before it goes to the button below it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  late Map<String, FocusNode> nodes;

  setUp(() => nodes = {});
  tearDown(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });

  Widget stop(String name) => Focus(
    focusNode: nodes[name] ??= FocusNode(debugLabel: name),
    child: SizedBox(height: 40, child: Text(name)),
  );

  // Twelve lines, most of them out of sight, and a button below them.
  Widget long(String name) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < 12; i++) ...[
                stop('$name$i'),
                SizedBox(height: i == 3 ? 700 : 10),
              ],
            ],
          ),
        ),
      ),
      stop('$name button'),
    ],
  );

  List<String> way(String name) => [
    for (var i = 0; i < 12; i++) '$name$i',
    '$name button',
  ];

  Future<void> expectTab(WidgetTester tester, List<String> way) async {
    nodes[way.first]!.requestFocus();
    await tester.pumpAndSettle();
    final gone = [way.first];
    for (var i = 1; i < way.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      gone.add(
        nodes.entries
                .where((entry) => entry.value.hasPrimaryFocus)
                .firstOrNull
                ?.key ??
            'elsewhere',
      );
    }
    expect(gone, way);
  }

  testWidgets('Tab in a page beside the sidebar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NeumorphicApp(
        home: NeumorphicChromeScope(
          brand: const NeumorphicBrand(name: Text('Library')),
          nav: [
            for (final name in ['Books', 'Settings'])
              NeumorphicNavItem(
                label: Text(name),
                icon: const SizedBox.square(dimension: 20),
                onPressed: () {},
              ),
          ],
          selectedIndex: 0,
          child: NeumorphicScaffold(scroll: false, body: long('line ')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);
    await expectTab(tester, way('line '));
  });
}
