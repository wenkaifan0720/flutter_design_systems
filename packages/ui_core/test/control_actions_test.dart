import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _copy = CustomSemanticsAction(label: 'Copy');

void main() {
  late List<String> done;
  setUp(() => done = []);
  final it = find.byKey(const ValueKey('it'));

  // Each node that a screen reader finds, by its name and what it can do.
  List<String> heard(WidgetTester tester) {
    final found = <String>[];
    bool visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      final can = [
        if (data.hasAction(SemanticsAction.tap)) 'tap',
        if (data.hasAction(SemanticsAction.longPress)) 'long press',
        // Without the hint of the long press, which has no name.
        ...[
          for (final id in data.customSemanticsActionIds ?? const <int>[])
            ?CustomSemanticsAction.getAction(id)!.label,
        ]..sort(),
      ];
      if (!node.isMergedIntoParent &&
          (data.label.isNotEmpty || can.isNotEmpty)) {
        found.add('${data.label}: ${can.join(', ')}');
      }
      node.visitChildren(visit);
      return true;
    }

    var root = tester.getSemantics(it);
    while (root.parent != null) {
      root = root.parent!;
    }
    visit(root);
    return found;
  }

  Widget placed(Widget child) => harness(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        key: const ValueKey('it'),
        width: 300,
        height: 56,
        child: child,
      ),
    ),
  );
  Widget more(Widget child, {bool wanted = true}) => RawControlActions(
    onLongPress: wanted ? () => done.add('menu') : null,
    onLongPressHint: 'Show menu',
    actions: {if (wanted) _copy: () => done.add('copy')},
    child: child,
  );
  Widget row({VoidCallback? onLongPress}) => RawButton(
    onPressed: () => done.add('open'),
    onLongPress: onLongPress,
    builder: (context, states, _) => const SizedBox.expand(child: Text('Path')),
  );
  Widget small() => RawButton(
    onPressed: () => done.add('give'),
    semanticLabel: 'Give',
    builder: (context, states, _) => const SizedBox(width: 40, height: 40),
  );
  Widget swipe(Widget child) => RawSwipeActions(
    endActions: [
      RawSwipeAction(label: 'Delete', onPressed: () => done.add('delete')),
    ],
    actionBuilder: (context, action, details) => Text(action.label),
    child: child,
  );

  testWidgets('a button has them on its one node', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(placed(more(row())));
    expect(heard(tester), ['Path: tap, long press, Copy']);
    final node = tester.getSemantics(find.text('Path'));
    node.owner!
      ..performAction(node.id, SemanticsAction.tap)
      ..performAction(node.id, SemanticsAction.longPress)
      ..performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(_copy),
      );
    expect(done, ['open', 'menu', 'copy']);
    expect(
      node.getSemanticsData(),
      isA<SemanticsData>().having(
        (data) => data.customSemanticsActionIds,
        'the hint of the long press',
        contains(
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction.overridingAction(
              hint: 'Show menu',
              action: SemanticsAction.longPress,
            ),
          ),
        ),
      ),
    );
    reader.dispose();
  });

  testWidgets('a small button at the end of a row stays by itself', (
    tester,
  ) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(
      placed(
        more(
          Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [row(), small()],
          ),
        ),
      ),
    );
    expect(heard(tester), ['Path: tap, long press, Copy', 'Give: tap']);
    reader.dispose();
  });

  testWidgets('a small button with nothing beside it has them', (tester) async {
    final reader = tester.ensureSemantics();
    for (final row in [
      Row(children: [small()]),
      Stack(children: [const SizedBox.expand(), small()]),
      Row(children: [const Spacer(), more(small(), wanted: false)]),
    ]) {
      await tester.pumpWidget(placed(more(row)));
      expect(heard(tester), ['Give: tap, long press, Copy']);
    }
    await tester.pumpWidget(
      placed(more(Row(children: [const Text('Path'), small()]))),
    );
    expect(heard(tester), ['Path: long press, Copy', 'Give: tap']);
    reader.dispose();
  });

  testWidgets('words are one node with them', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(
      placed(more(const Column(children: [Text('Path'), Text('Today')]))),
    );
    expect(heard(tester), ['Path\nToday: long press, Copy']);
    await tester.pumpWidget(
      placed(more(Row(children: [const Text('Path'), small()]))),
    );
    expect(heard(tester), ['Path: long press, Copy', 'Give: tap']);
    reader.dispose();
  });

  testWidgets('a swipe row round it, or in it, adds its own', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(placed(swipe(more(row()))));
    expect(heard(tester), ['Path: tap, long press, Copy, Delete']);
    await tester.pumpWidget(placed(swipe(more(const Text('Path')))));
    expect(heard(tester), ['Path: long press, Copy, Delete']);
    await tester.pumpWidget(placed(swipe(more(row(), wanted: false))));
    expect(heard(tester), ['Path: tap, Delete']);
    await tester.pumpWidget(
      placed(swipe(more(const Text('Path'), wanted: false))),
    );
    expect(heard(tester), ['Path: Delete']);
    await tester.pumpWidget(placed(more(swipe(row()))));
    expect(heard(tester), ['Path: tap, long press, Copy, Delete']);
    reader.dispose();
  });

  testWidgets('a control keeps a long press of its own', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(
      placed(more(row(onLongPress: () => done.add('own')))),
    );
    expect(heard(tester), ['Path: tap, long press, Copy']);
    tester.semantics.longPress(find.semantics.byLabel('Path'));
    expect(done, ['own']);
    reader.dispose();
  });

  testWidgets('they come and go with what is given', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(placed(more(row(), wanted: false)));
    expect(heard(tester), ['Path: tap']);
    await tester.pumpWidget(placed(more(row())));
    expect(heard(tester), ['Path: tap, long press, Copy']);
    await tester.pumpWidget(placed(more(row(), wanted: false)));
    expect(heard(tester), ['Path: tap']);
    reader.dispose();
  });

  testWidgets('a button nobody hears does not take them away', (tester) async {
    final reader = tester.ensureSemantics();
    await tester.pumpWidget(
      placed(
        more(
          Stack(
            children: [
              ExcludeSemantics(child: row()),
              const Text('Words'),
            ],
          ),
        ),
      ),
    );
    expect(heard(tester), ['Words: long press, Copy']);
    reader.dispose();
  });
}
