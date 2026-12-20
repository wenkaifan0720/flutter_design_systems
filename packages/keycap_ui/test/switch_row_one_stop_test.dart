// A switch row is one stop. Tab reaches the row, which a screen reader
// hears as the switch, focused, and the next Tab leaves it: the switch at
// its end never takes the focus apart from the row, where Tab stopped twice
// and the second stop said nothing. A press on the switch still turns it.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart' show Material;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import '../example/lib/kit_gallery/kit.dart';

/// Tab from [from] until [to]: the stops between.
Future<List<FocusNode>> _walk(
  WidgetTester tester,
  FocusNode from,
  FocusNode to,
) async {
  from.requestFocus();
  await tester.pump();
  final stops = <FocusNode>[];
  for (var i = 0; i < 20; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus!;
    if (focus == to) return stops;
    stops.add(focus);
  }
  fail('Tab never came to the end');
}

/// Whether the node a screen reader has for [focus] says it holds the focus.
bool _heard(FocusNode focus) {
  RenderObject? box = focus.context!.findRenderObject();
  while (box != null) {
    final node = box.debugSemantics;
    if (node != null) {
      return node.getSemanticsData().flagsCollection.isFocused ==
          Tristate.isTrue;
    }
    box = box.parent;
  }
  return false;
}

/// Focus stops either side of [child], to Tab from and to.
Widget _between(FocusNode before, FocusNode after, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Focus(focusNode: before, child: const SizedBox(width: 8, height: 8)),
    child,
    Focus(focusNode: after, child: const SizedBox(width: 8, height: 8)),
  ],
);

void main() {
  testWidgets('Tab stops on a switch row once, heard as the switch', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final before = FocusNode(debugLabel: 'before');
    final after = FocusNode(debugLabel: 'after');
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(390 * 2, 1400);
    addTearDown(tester.view.reset);
    var on = false;
    await tester.pumpWidget(
      kitApp(
        brightness: Brightness.light,
        home: Material(
          child: Align(
            alignment: Alignment.topCenter,
            child: StatefulBuilder(
              builder: (context, setState) => _between(
                before,
                after,
                KeycapSwitchListTile(
                  title: const Text('Reminder'),
                  value: on,
                  onChanged: (v) => setState(() => on = v),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final stops = await _walk(tester, before, after);
    expect(stops, hasLength(1), reason: 'the row, not the switch as well');
    stops.single.requestFocus();
    await tester.pump();
    expect(_heard(stops.single), isTrue);
    await tester.tap(find.byType(KeycapSwitch));
    await tester.pumpAndSettle();
    expect(on, isTrue, reason: 'a press on the switch turns it');
    semantics.dispose();
  });
}
