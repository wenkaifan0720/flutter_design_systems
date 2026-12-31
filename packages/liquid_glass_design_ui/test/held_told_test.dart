import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What a screen reader finds of a held thing.
void main() {
  late List<String> done;
  setUp(() => done = []);
  VoidCallback say(String what) =>
      () => done.add(what);

  // Each node by its name and what it can do.
  List<String> heard(WidgetTester t) {
    final found = <String>[];
    void walk(SemanticsNode node) {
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
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return found;
  }

  Widget held(Widget child) => GlassContextMenu(
    items: [
      GlassMenuItem(label: 'Copy', onPressed: say('copy')),
      const GlassMenuItem(label: 'Off', onPressed: null),
      const GlassMenuItem.divider(),
      GlassMenuItem.submenu(
        label: 'Move',
        items: [GlassMenuItem(label: 'Work', onPressed: say('work'))],
      ),
    ],
    child: child,
  );
  const menu = 'Copy, Move, Work, Show menu';

  final kinds = <String, (Widget Function(), String)>{
    'a row': (
      () => GlassListRow(title: const Text('Path'), onTap: say('tap')),
      'Path: tap, long press, $menu',
    ),
    'a row that does nothing': (
      () => const GlassListRow(title: Text('Path'), subtitle: Text('Today')),
      'Path\nToday: long press, $menu',
    ),
    'a card': (
      () => GlassCard(onPressed: say('tap'), child: const Text('Path')),
      'Path: tap, long press, $menu',
    ),
    'a card with a name': (
      () => GlassCard(
        onPressed: say('tap'),
        semanticLabel: 'Path',
        child: const Text('Something else'),
      ),
      'Path: tap, long press, $menu',
    ),
    'a card that does nothing': (
      () => const GlassCard(child: Text('Path')),
      'Path: long press, $menu',
    ),
    'a button': (
      () => GlassButton(onPressed: say('tap'), child: const Text('Path')),
      'Path: tap, long press, $menu',
    ),
    'a round button': (
      () => GlassButton.round(
        onPressed: say('tap'),
        semanticLabel: 'Path',
        icon: const SizedBox.square(dimension: 20),
      ),
      'Path: tap, long press, $menu',
    ),
    'words': (() => const Text('Path'), 'Path: long press, $menu'),
  };
  Widget placed(Widget child) => stage(
    Overlay.wrap(
      child: Center(child: SizedBox(width: 300, child: child)),
    ),
  );

  for (final MapEntry(key: kind, value: (child, said)) in kinds.entries) {
    for (final goes in [false, true]) {
      testWidgets('$kind${goes ? ' that can be carried' : ''} is one thing', (
        t,
      ) async {
        final reader = t.ensureSemantics();
        await t.pumpWidget(
          placed(
            held(goes ? GlassDraggable<int>(data: 1, child: child()) : child()),
          ),
        );
        expect(heard(t), [said]);
        final node = find.semantics.byLabel(RegExp('^Path')).evaluate().single;
        if (said.contains('tap')) {
          node.owner!.performAction(node.id, SemanticsAction.tap);
          expect(done, ['tap']);
        }
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Copy'),
          ),
        );
        expect(done.last, 'copy');
        node.owner!.performAction(node.id, SemanticsAction.longPress);
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        reader.dispose();
      });
    }
  }

  testWidgets('a row that also swipes is one thing', (t) async {
    final reader = t.ensureSemantics();
    Widget row() => GlassListRow(title: const Text('Path'), onTap: say('tap'));
    Widget swiped(Widget child) => GlassSwipeRow(
      endActions: [
        GlassSwipeAction(
          label: 'Delete',
          icon: const SizedBox(),
          onPressed: say('delete'),
        ),
      ],
      child: child,
    );
    await t.pumpWidget(placed(swiped(held(row()))));
    expect(heard(t), [
      'Path: tap, long press, Copy, Delete, Move, Work, Show menu',
    ]);
    await t.pumpWidget(placed(held(swiped(row()))));
    expect(heard(t), [
      'Path: tap, long press, Copy, Delete, Move, Work, Show menu',
    ]);
    reader.dispose();
  });

  testWidgets('a button beside a row stays a thing of its own', (t) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(
      placed(
        held(
          Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [
              GlassListRow(title: const Text('Path'), onTap: say('tap')),
              GlassButton.round(
                onPressed: say('give'),
                semanticLabel: 'Give',
                icon: const SizedBox.square(dimension: 20),
              ),
            ],
          ),
        ),
      ),
    );
    expect(heard(t), ['Path: tap, long press, $menu', 'Give: tap']);
    reader.dispose();
  });
}
