// 2.0's widget slots on list-like parts: a menu item's and a select
// option's labelWidget (Flutter's DropdownMenuEntry name), a select's label
// and hint widgets, a tree's iconBuilder and a step progress's labelBuilder.
// The strings stay what a screen reader hears.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

void main() {
  testWidgets("a select draws its label, hint and chosen option's widgets", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget select(String? value) => columnHost(
      MinimalSelect<String>(
        labelText: 'Repeats',
        label: const Text('Repeats', key: ValueKey('label')),
        hint: const Text('Pick one', key: ValueKey('hint')),
        value: value,
        options: const [
          MinimalSelectOption(
            'd',
            'Daily',
            labelWidget: Text('Every day', key: ValueKey('daily')),
          ),
          MinimalSelectOption('w', 'Weekly'),
        ],
        onChanged: (_) {},
      ),
    );
    await tester.pumpWidget(select(null));
    expect(find.byKey(const ValueKey('label')), findsOneWidget);
    expect(find.byKey(const ValueKey('hint')), findsOneWidget);
    await tester.pumpWidget(select('d'));
    expect(find.byKey(const ValueKey('hint')), findsNothing);
    expect(find.byKey(const ValueKey('daily')), findsOneWidget);
    // The words heard stay the option's label.
    expect(find.bySemanticsLabel(RegExp('Daily')), findsWidgets);
    semantics.dispose();
  });

  testWidgets("a menu draws an option's labelWidget", (tester) async {
    await tester.pumpWidget(
      columnHost(
        MinimalSelect<String>(
          labelText: 'Repeats',
          value: null,
          options: const [
            MinimalSelectOption(
              'd',
              'Daily',
              labelWidget: Text('Every day', key: ValueKey('daily')),
            ),
            MinimalSelectOption('w', 'Weekly'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.byType(MinimalSelect<String>));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('daily')), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
  });

  testWidgets("a tree draws iconBuilder's widget for each node", (
    tester,
  ) async {
    const kids = {
      'src': ['main.dart'],
    };
    await tester.pumpWidget(
      columnHost(
        MinimalTreeView<String>(
          roots: const ['src'],
          childrenOf: (n) => kids[n] ?? const [],
          labelOf: (n) => n,
          initiallyExpanded: const ['src'],
          iconBuilder: (context, node, open) =>
              SizedBox.square(key: ValueKey('icon $node $open'), dimension: 9),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('icon src true')), findsOneWidget);
    expect(find.byKey(const ValueKey('icon main.dart false')), findsOneWidget);
  });

  testWidgets("a step progress draws labelBuilder's names", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      columnHost(
        MinimalStepProgress(
          steps: const ['Account', 'Plan', 'Pay'],
          current: 1,
          labelBuilder: (context, i) => Text('Step $i', key: ValueKey('s$i')),
        ),
      ),
    );
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(ValueKey('s$i')), findsOneWidget);
    }
    // A screen reader still hears the step's name.
    expect(find.bySemanticsLabel(RegExp('Plan')), findsWidgets);
    semantics.dispose();
  });
}
