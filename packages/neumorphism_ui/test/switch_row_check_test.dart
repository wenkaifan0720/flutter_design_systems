// NeumorphicSwitchRow.check twins the switch row for a thing ticked off: its
// box ends on the row's end edge where the switch's slot ends, the rows stand
// at one height, a press anywhere on the row ticks it, and a screen reader
// hears one checkbox named by the row's words.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

Future<void> _pump(
  WidgetTester tester, {
  bool done = false,
  ValueChanged<bool>? onDone,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    neumorphicApp(
      Directionality(
        textDirection: direction,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeumorphicSwitchRow.check(
                label: const Text('Done'),
                value: done,
                onChanged: onDone ?? (_) {},
              ),
              NeumorphicSwitchRow(
                label: const Text('Reminder'),
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _mark => find.descendant(
  of: find.byType(NeumorphicSwitchRow).first,
  matching: find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_CheckMark',
  ),
);

void main() {
  setUpAll(loadNeumorphicFonts);

  testWidgets('the box ends where the switch ends, at one row height', (
    tester,
  ) async {
    await _pump(tester);
    final rows = find.byType(NeumorphicSwitchRow);
    final box = tester.getRect(_mark);
    final slot = tester.getRect(find.byType(NeumorphicSwitch));
    expect(box.right, slot.right);
    expect(box.right, tester.getRect(rows.at(0)).right);
    expect(
      tester.getSize(rows.at(0)).height,
      tester.getSize(rows.at(1)).height,
    );
  });

  testWidgets('right to left, the box stands at the left with the switch', (
    tester,
  ) async {
    await _pump(tester, direction: TextDirection.rtl);
    expect(
      tester.getRect(_mark).left,
      tester.getRect(find.byType(NeumorphicSwitch)).left,
    );
  });

  testWidgets('a tap on the words ticks it', (tester) async {
    bool? told;
    await _pump(tester, onDone: (v) => told = v);
    await tester.tap(find.text('Done'));
    expect(told, isTrue);
  });

  testWidgets('a screen reader hears one checkbox', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, done: true);
    expect(
      tester.getSemantics(find.byType(NeumorphicSwitchRow).first),
      isSemantics(
        label: 'Done',
        hasCheckedState: true,
        isChecked: true,
        hasToggledState: false,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
