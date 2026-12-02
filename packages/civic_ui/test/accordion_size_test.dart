// An accordion's triggers take an app's size slots as Material's buttons do: the part's style, then its theme slot,
// then Civic's own (the "Show all sections" line a control high, a section's heading as tall as its words). Through
// 2.1.0's first cut neither trigger read minimumSize, maximumSize or fixedSize. A box smaller than the floor keeps
// the floor's target.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _sections = [
  CivicAccordionSection(title: 'Fees', child: Text('Ten pounds.')),
  CivicAccordionSection(title: 'Hours', child: Text('Nine to five.')),
];

Future<void> _pump(
  WidgetTester tester,
  CivicThemeData theme, {
  CivicStyle? style,
  ValueChanged<Set<int>>? onExpandedChanged,
  List<CivicAccordionSection> sections = _sections,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(480, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: 360,
              child: CivicAccordion(
                sections: sections,
                style: style,
                onExpandedChanged: onExpandedChanged,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The pressable a trigger's words stand in: what a tap reaches and what draws.
Rect _trigger(WidgetTester tester, String words) => tester.getRect(
  find
      .ancestor(
        of: find.text(words),
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'RawButton',
        ),
      )
      .first,
);

void main() {
  final day = CivicThemeData.light();

  testWidgets('untouched, the show-all line stands a control high', (
    tester,
  ) async {
    await _pump(tester, day);
    expect(_trigger(tester, 'Show all sections').height, day.controlHeight);
  });

  testWidgets("the theme's minimumSize raises both triggers", (tester) async {
    await _pump(tester, day);
    final heading = _trigger(tester, 'Fees').height;
    expect(heading, lessThan(88));
    await _pump(
      tester,
      day.copyWith(
        accordionStyle: const CivicStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 88)),
        ),
      ),
    );
    expect(_trigger(tester, 'Show all sections').height, 88);
    expect(_trigger(tester, 'Fees').height, 88);
    expect(_trigger(tester, 'Hours').height, 88);
  });

  testWidgets("the part's own fixedSize sets both triggers' height", (
    tester,
  ) async {
    await _pump(
      tester,
      day,
      style: const CivicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(92)),
      ),
    );
    expect(_trigger(tester, 'Show all sections').height, 92);
    expect(_trigger(tester, 'Fees').height, 92);
  });

  testWidgets("the part's own style wins over its theme slot", (tester) async {
    await _pump(
      tester,
      day.copyWith(
        accordionStyle: const CivicStyle(
          fixedSize: WidgetStatePropertyAll(Size.fromHeight(120)),
        ),
      ),
      style: const CivicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(100)),
      ),
    );
    expect(_trigger(tester, 'Fees').height, 100);
  });

  testWidgets('a show-all line smaller than the floor keeps a 40 target', (
    tester,
  ) async {
    // The line alone (no sections): a section's heading, two lines of words, can't stand 32 high.
    Set<int>? pressed;
    await _pump(
      tester,
      day,
      style: const CivicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(32)),
      ),
      sections: const [],
      onExpandedChanged: (open) => pressed = open,
    );
    final line = _trigger(tester, 'Show all sections');
    expect(line.height, 32);
    // Three pixels above the drawn line, inside its 40-high target.
    await tester.tapAt(Offset(line.left + 20, line.top - 3));
    await tester.pumpAndSettle();
    expect(pressed, isNotNull);
  });

  testWidgets('right to left, an asked height holds', (tester) async {
    await _pump(
      tester,
      day,
      style: const CivicStyle(minimumSize: WidgetStatePropertyAll(Size(0, 88))),
      direction: TextDirection.rtl,
    );
    expect(_trigger(tester, 'Fees').height, 88);
    expect(_trigger(tester, 'Show all sections').height, 88);
  });
}
