// A control the keys reach says so on its own node: Tab onto a switch, a
// checkbox, a slider or a rating and a screen reader hears it focused there, and on the
// web the browser's focus goes there with it. Its node is still its only
// one.
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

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
  for (final (name, label, build) in [
    (
      'a switch',
      'Wi-Fi',
      () =>
          FrostedSwitch(semanticLabel: 'Wi-Fi', value: true, onChanged: (_) {}),
    ),
    (
      'a slider',
      'Volume',
      () =>
          FrostedSlider(semanticLabel: 'Volume', value: 0.5, onChanged: (_) {}),
    ),
    (
      'a checkbox',
      'Agree',
      () => FrostedCheckbox(
        semanticLabel: 'Agree',
        value: false,
        onChanged: (_) {},
      ),
    ),
    (
      'a rating',
      'Rating',
      () => FrostedRating(semanticLabel: 'Rating', value: 3, onChanged: (_) {}),
    ),
  ]) {
    testWidgets('$name: Tab stops on it once, and its node says so', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final before = FocusNode(debugLabel: 'before');
      final after = FocusNode(debugLabel: 'after');
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          home: FrostedScaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: _between(before, after, build()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final stops = await _walk(tester, before, after);
      expect(stops, hasLength(1));
      // Tab came back to the stop after it; go back onto the control.
      stops.single.requestFocus();
      await tester.pump();
      expect(_heard(stops.single), isTrue);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      semantics.dispose();
    });
  }
}
