import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/painted.dart';

// The state audit: on the web a Tab reached the slider and nothing showed.
// The browser's focus stands on the slider's own node (its range input), and
// Minimal's slider said its focus on a node of its own beside it: two stops,
// and the slider's showed nothing.
// The node now says the focus and takes it, as every other part's node does.

const _frame = ValueKey('frame');

Future<void> _pump(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinimalApp(
      debugShowCheckedModeBanner: false,
      home: Center(
        child: RepaintBoundary(
          key: _frame,
          // A ground under the slider: a rule read against nothing is no
          // darker than nothing.
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: 280,
                child: MinimalSlider(
                  label: const Text('Goal'),
                  value: 30,
                  min: 10,
                  max: 50,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<SemanticsNode> _nodes(WidgetTester tester) {
  final all = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    all.add(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return all;
}

SemanticsNode _slider(WidgetTester tester) => _nodes(tester)
    .singleWhere((node) => node.getSemanticsData().flagsCollection.isSlider);

void main() {
  testWidgets("a focus given through the slider's node reaches the slider "
      'and shows', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    // A key first: the focus shows after the keyboard, as after a Tab.
    await tester.sendKeyEvent(LogicalKeyboardKey.shift);
    await tester.pumpAndSettle();
    final rest = await paintedPixels(tester, find.byKey(_frame));

    final node = _slider(tester);
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.focus),
      isTrue,
      reason:
          "the slider's node takes no focus: the browser's focus stops "
          'on it and nothing shows',
    );
    node.owner!.performAction(node.id, SemanticsAction.focus);
    await tester.pumpAndSettle();

    final shown = paintedChange(
      rest,
      await paintedPixels(tester, find.byKey(_frame)),
    );
    expect(shown.most, greaterThanOrEqualTo(90), reason: '$shown');
    expect(shown.strong, greaterThan(0), reason: '$shown');
    expect(
      _slider(tester).getSemanticsData().flagsCollection.isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets("Tab to the slider: its node says the focus, and it is the "
      'one stop', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final stops = _nodes(tester).where(
      (node) =>
          node.getSemanticsData().flagsCollection.isFocused != Tristate.none,
    );
    expect(stops, hasLength(1), reason: 'one slider, one stop');
    expect(stops.single.getSemanticsData().flagsCollection.isSlider, isTrue);

    final rest = await paintedPixels(tester, find.byKey(_frame));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      _slider(tester).getSemanticsData().flagsCollection.isFocused,
      Tristate.isTrue,
    );
    final shown = paintedChange(
      rest,
      await paintedPixels(tester, find.byKey(_frame)),
    );
    expect(shown.most, greaterThanOrEqualTo(90), reason: '$shown');
    handle.dispose();
  });
}
