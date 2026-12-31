// RawRadioButton is Flutter's RawRadio with one difference: a click or a tap
// leaves no focus showing.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

/// Three radio buttons that say their states, the last one disabled.
class _Days extends StatefulWidget {
  const _Days({this.first});

  final FocusNode? first;

  @override
  State<_Days> createState() => _DaysState();
}

class _DaysState extends State<_Days> {
  String? _chosen = 'Day';

  @override
  Widget build(BuildContext context) => RadioGroup<String>(
    groupValue: _chosen,
    onChanged: (value) => setState(() => _chosen = value),
    child: RawRadioGroupTraversal<String>(
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in const ['Day', 'Week', 'Month'])
              RawRadioButton<String>(
                key: ValueKey(name),
                value: name,
                focusNode: name == 'Day' ? widget.first : null,
                groupRegistry: RadioGroup.maybeOf<String>(context),
                enabled: name != 'Month',
                builder: (context, radio, states) => SizedBox(
                  width: 200,
                  height: 40,
                  child: Text(
                    [
                      name,
                      for (final state in const [
                        WidgetState.focused,
                        WidgetState.selected,
                        WidgetState.disabled,
                      ])
                        if (states.contains(state)) state.name,
                      if (radio.downPosition != null) 'pressed',
                    ].join(' '),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

List<String> _said(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text))) text.data!,
];

Future<void> _click(WidgetTester tester, String name) async {
  await tester.tap(
    find.byKey(ValueKey(name)),
    kind: PointerDeviceKind.mouse,
    warnIfMissed: false,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the focus shows after a key and goes with a click', (
    tester,
  ) async {
    await tester.pumpWidget(harness(const Center(child: _Days())));
    const rest = ['Day selected', 'Week', 'Month disabled'];
    expect(_said(tester), rest);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_said(tester).first, 'Day focused selected');
    await _click(tester, 'Day');
    expect(_said(tester), rest);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_said(tester), ['Day', 'Week focused selected', 'Month disabled']);
    await _click(tester, 'Day');
    expect(_said(tester), rest);
  });

  testWidgets("a click through a browser's semantics shows no focus", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(const Center(child: _Days())));
    // The browser focuses the node and then taps it; no press reaches the app.
    final node = tester.getSemantics(find.byKey(const ValueKey('Week')));
    for (final type in [SemanticsAction.focus, SemanticsAction.tap]) {
      tester.binding.platformDispatcher.onSemanticsActionEvent!(
        SemanticsActionEvent(
          type: type,
          viewId: tester.view.viewId,
          nodeId: node.id,
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(_said(tester), ['Day', 'Week selected', 'Month disabled']);
    semantics.dispose();
  });

  testWidgets('a press shows while it is held', (tester) async {
    await tester.pumpWidget(harness(const Center(child: _Days())));
    final hand = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('Week'))),
    );
    await tester.pump(kPressTimeout);
    expect(_said(tester)[1], 'Week pressed');
    await hand.up();
    await tester.pumpAndSettle();
    expect(_said(tester)[1], 'Week selected');
  });

  testWidgets('a disabled one is no Tab stop and takes no press', (
    tester,
  ) async {
    final after = FocusNode();
    addTearDown(after.dispose);
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            const _Days(),
            Focus(focusNode: after, child: const SizedBox(height: 40)),
          ],
        ),
      ),
    );
    await _click(tester, 'Month');
    expect(_said(tester), ['Day selected', 'Week', 'Month disabled']);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_said(tester).first, 'Day focused selected');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(after.hasPrimaryFocus, isTrue);
  });

  testWidgets("the caller's focus node is used, and one of its own without", (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    Future<void> show(FocusNode? first) =>
        tester.pumpWidget(harness(Center(child: _Days(first: first))));
    await show(node);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    expect(_said(tester).first, 'Day focused selected');
    await show(null);
    await tester.pumpAndSettle();
    expect(node.parent, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_said(tester).first, 'Day focused selected');
  });
}
