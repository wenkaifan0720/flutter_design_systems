// A time picker's up and down keys are the pointer's. The figures hold the
// keyboard (the arrows change them) and say what the keys do, so Tab goes
// from figure to figure and every stop is heard focused; it stopped on the
// keys too, where a screen reader heard nothing. A press on a key still
// changes its figure.
import 'dart:ui' show Tristate;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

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
  testWidgets('Tab passes the keys and stops on the figures, each heard', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final before = FocusNode(debugLabel: 'before');
    final after = FocusNode(debugLabel: 'after');
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(390 * 2, 1200);
    addTearDown(tester.view.reset);
    var time = const RawTimeOfDay(hour: 9, minute: 30);
    await tester.pumpWidget(
      ApplianceApp(
        brightness: Brightness.light,
        home: Align(
          alignment: Alignment.topCenter,
          child: StatefulBuilder(
            builder: (context, setState) => _between(
              before,
              after,
              ApplianceTimePicker(
                value: time,
                onChanged: (v) => setState(() => time = v),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final stops = await _walk(tester, before, after);
    expect(stops, isNotEmpty);
    for (final stop in stops) {
      stop.requestFocus();
      await tester.pump();
      expect(_heard(stop), isTrue, reason: '${stop.context!.widget}');
    }
    final hour = time.hour;
    await tester.tap(
      find
          .descendant(
            of: find.byType(ApplianceTimePicker),
            matching: find.byType(RawButton),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(time.hour, isNot(hour), reason: 'a press on a key changes it');
    semantics.dispose();
  });
}
