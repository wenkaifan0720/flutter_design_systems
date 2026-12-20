// A row's "more" key keeps a node of its own: Tab stops on the row and then
// on the key, and a screen reader (on the web, the browser's focus) goes
// with it to each, not twice to the row.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

/// The node a screen reader has for [focus]: its own, or the one it is merged
/// into, which is the one the browser's focus goes to on the web.
SemanticsNode heardNode(FocusNode focus) {
  RenderObject? box = focus.context!.findRenderObject();
  while (box!.debugSemantics == null) {
    box = box.parent;
  }
  var node = box.debugSemantics!;
  while (node.isMergedIntoParent) {
    node = node.parent!;
  }
  return node;
}

Future<SemanticsNode> tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
  return heardNode(FocusManager.instance.primaryFocus!);
}

Widget row({Widget? trailing}) => StreamlineApp(
  home: Center(
    child: SizedBox(
      width: 320,
      child: StreamlineListTile(
        title: const Text('Proof the map'),
        subtitle: const Text('Open studio'),
        onTap: () {},
        trailing: trailing,
      ),
    ),
  ),
);

void main() {
  testWidgets('a row and its more key are two nodes', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      row(
        trailing: StreamlineIconButton(
          icon: const StreamlineIcon(StreamlineIcons.more),
          semanticLabel: 'More',
          flat: true,
          onPressed: () {},
        ),
      ),
    );
    final tile = await tab(tester);
    final key = await tab(tester);
    expect(key, isNot(same(tile)));
    expect(tile.getSemanticsData().label, isNot(contains('More')));
    expect(tile.getSemanticsData().label, contains('Proof the map'));
    expect(key.getSemanticsData().label, 'More');
    for (final node in [tile, key]) {
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
    }
    expect(key.getSemanticsData().flagsCollection.isFocused, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('a row with nothing at its end is one node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(row());
    final tile = await tab(tester);
    expect(tile.getSemanticsData().label, 'Proof the map\nOpen studio');
    expect(tile.getSemanticsData().flagsCollection.isFocused, Tristate.isTrue);
    semantics.dispose();
  });
}
