// A number field is one stop, heard: Tab reaches the number (its keys are
// the pointer's) and a screen reader hears the number focused there, where
// it heard nothing as the focus came, and on the web the browser's focus
// stayed on the field before. Its words are still the number's own.
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/plain_page.dart';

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
  testWidgets('Tab stops on a number field once, and its node says so', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final before = FocusNode(debugLabel: 'before');
    final after = FocusNode(debugLabel: 'after');
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TermApp(
        home: plainPage(
          _between(
            before,
            after,
            TermNumberField(
              value: 5,
              max: 9,
              onChanged: (_) {},
              semanticLabel: 'Guests',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final stops = await _walk(tester, before, after);
    expect(stops, hasLength(1));
    stops.single.requestFocus();
    await tester.pump();
    expect(_heard(stops.single), isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Guests')),
      isSemantics(label: 'Guests', value: '5'),
    );
    semantics.dispose();
  });
}
