import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _names = ['Home', 'Search', 'You'];

void main() {
  Widget navigation(
    RawNavigationMode mode, {
    int selected = 1,
    List<String> names = _names,
    ValueChanged<int>? onSelected,
    bool named = false,
    String? semanticLabel,
    Widget Function(int i)? inside,
  }) => harness(
    RawNavigationGroup(
      mode: mode,
      semanticLabel: semanticLabel,
      selectedIndex: selected,
      count: names.length,
      child: Flex(
        direction: mode.isHorizontal ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, name) in names.indexed)
            RawNavigationItem(
              key: ValueKey(name),
              index: i,
              child: RawButton(
                onPressed: () => onSelected?.call(i),
                semanticLabel: named ? name : null,
                excludeSemantics: named,
                builder: (context, states, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      states.contains(WidgetState.focused) ? '$name *' : name,
                    ),
                    ?inside?.call(i),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  testWidgets('one tab stop at the selected destination; the arrows move and '
      'Enter opens', (tester) async {
    final opened = <int>[];
    await tester.pumpWidget(
      navigation(RawNavigationMode.rail, onSelected: opened.add),
    );
    await press(tester, LogicalKeyboardKey.tab);
    expect(find.text('Search *'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('You *'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.home);
    expect(find.text('Home *'), findsOneWidget);
    expect(opened, isEmpty);
    await press(tester, LogicalKeyboardKey.enter);
    expect(opened, [0]);
    // A destination goes, and its focus node with it.
    await tester.pumpWidget(
      navigation(RawNavigationMode.rail, names: ['Search', 'You']),
    );
    expect(tester.takeException(), isNull);
  });

  for (final named in [false, true]) {
    testWidgets('a screen reader hears tabs with their position'
        '${named ? ', from a name' : ''}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(navigation(RawNavigationMode.bar, named: named));
      for (final (i, name) in _names.indexed) {
        expect(
          tester.getSemantics(find.byKey(ValueKey(name))),
          isSemantics(
            label: '$name\nTab ${i + 1} of 3',
            role: SemanticsRole.tab,
            isSelected: i == 1,
            hasSelectedState: true,
            hasTapAction: true,
          ),
        );
      }
      semantics.dispose();
    });
  }

  testWidgets('a sidebar is the navigation menu to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(navigation(RawNavigationMode.sidebar));
    expect(find.bySemanticsLabel('Navigation menu'), findsOneWidget);
    await tester.pumpWidget(
      navigation(RawNavigationMode.sidebar, semanticLabel: 'Mailboxes'),
    );
    expect(find.bySemanticsLabel('Mailboxes'), findsOneWidget);
    expect(find.bySemanticsLabel('Navigation menu'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a button between the tabs of a bar stands beside the tab bar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget bar({required bool button}) => harness(
      RawNavigationGroup(
        mode: RawNavigationMode.bar,
        selectedIndex: 1,
        count: 2,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, name) in ['Home', 'Search'].indexed) ...[
              if (button && i == 1)
                RawButton(
                  onPressed: () {},
                  builder: (context, states, _) => const Text('New'),
                ),
              RawNavigationItem(
                index: i,
                child: RawButton(
                  onPressed: () {},
                  builder: (context, states, _) => Text(name),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    SemanticsRole? around(String name) =>
        tester.getSemantics(find.text(name)).parent?.role;
    for (final button in [false, true, false]) {
      await tester.pumpWidget(bar(button: button));
      expect(tester.takeException(), isNull);
      expect(around('Home'), SemanticsRole.tabBar);
      expect(around('Search'), SemanticsRole.tabBar);
      if (button) expect(around('New'), isNot(SemanticsRole.tabBar));
    }
    semantics.dispose();
  });

  testWidgets('a button in a destination stays a button, with its own focus', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var pressed = 0;
    await tester.pumpWidget(
      navigation(
        RawNavigationMode.rail,
        inside: (i) => RawButton(
          onPressed: () => pressed++,
          builder: (context, states, _) => Text('Close $i'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Close 0'));
    expect(pressed, 1);
    semantics.dispose();
  });

  testWidgets(
    'in the navigation of a shell it leaves everything to the shell',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 700,
            height: 500,
            child: RawAdaptiveShell(
              mode: RawNavigationMode.bar,
              destinations: [
                for (final name in _names)
                  RawNavigationDestination(label: name, icon: const SizedBox()),
              ],
              selectedIndex: 1,
              onDestinationSelected: (_) {},
              destinationBuilder: (context, destination, details) =>
                  Text(destination.label),
              navigationBuilder: (context, details) => RawNavigationGroup(
                mode: details.mode,
                selectedIndex: details.selectedIndex,
                count: details.destinations.length,
                child: Row(children: details.destinations),
              ),
              body: const SizedBox(),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(RegExp('Tab 2 of 3')), findsOneWidget);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(
        tester.getSemantics(find.text('You')),
        isSemantics(isFocused: true),
      );
      semantics.dispose();
    },
  );

  testWidgets('outside a group an item changes nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        RawNavigationItem(
          index: 0,
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Home'),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isButton: true),
    );
    semantics.dispose();
  });
}
