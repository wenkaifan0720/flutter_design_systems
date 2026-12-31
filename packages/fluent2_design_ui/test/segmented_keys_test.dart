// A segmented button is one stop for Tab, at the chosen segment, and the focus
// goes along with the choice.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<String Function()> pump(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
  }) async {
    var value = 'Day';
    await tester.pumpWidget(
      Fluent2App(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: direction,
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                Fluent2SegmentedButton<String>(
                  semanticLabel: 'View',
                  segments: const [
                    Fluent2ButtonSegment('Day', 'Day'),
                    Fluent2ButtonSegment('Week', 'Week', enabled: false),
                    Fluent2ButtonSegment('Month', 'Month'),
                    Fluent2ButtonSegment('Year', 'Year'),
                  ],
                  value: value,
                  onChanged: (next) => setState(() => value = next),
                ),
                Fluent2Button(onPressed: () {}, child: const Text('After')),
              ],
            ),
          ),
        ),
      ),
    );
    return () => value;
  }

  // The name of what has the focus.
  String focused(WidgetTester tester) {
    final node = FocusManager.instance.primaryFocus!;
    final text = find.descendant(
      of: find.byElementPredicate((e) => e == node.context),
      matching: find.byType(Text),
    );
    return tester.widget<Text>(text.first).data!;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('the focus goes along with the choice', (tester) async {
    final value = await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focused(tester), 'Day');
    for (final (key, name) in [
      (LogicalKeyboardKey.arrowRight, 'Month'),
      (LogicalKeyboardKey.arrowRight, 'Year'),
      (LogicalKeyboardKey.arrowRight, 'Day'),
      (LogicalKeyboardKey.arrowLeft, 'Year'),
      (LogicalKeyboardKey.home, 'Day'),
      (LogicalKeyboardKey.end, 'Year'),
    ]) {
      await press(tester, key);
      expect(value(), name, reason: key.keyLabel);
      expect(focused(tester), name, reason: key.keyLabel);
    }
    await press(tester, LogicalKeyboardKey.space);
    expect(value(), 'Year');
  });

  testWidgets('Tab goes on from it, and back to the chosen segment', (
    tester,
  ) async {
    final value = await pump(tester);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    expect(focused(tester), 'Month');
    await press(tester, LogicalKeyboardKey.tab);
    expect(focused(tester), 'After');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    expect(focused(tester), 'Month');
    expect(value(), 'Month');
  });

  testWidgets('right to left, Left goes to the next segment', (tester) async {
    final value = await pump(tester, direction: TextDirection.rtl);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(value(), 'Month');
    expect(focused(tester), 'Month');
  });
}
