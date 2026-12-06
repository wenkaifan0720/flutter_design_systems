// A style's fill on a plain button (and on a split button's face) is its
// ground at rest, as RawStyle's fill is; a press deepens it. Without one the
// ground shows only under a press, as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

const _ground = Color(0xFF2B5D8C);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    TermTheme(
      data: TermThemeData.dark(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

TermBracketPainter _painter(WidgetTester tester, Finder of) => tester
    .widgetList<CustomPaint>(
      find.descendant(of: of, matching: find.byType(CustomPaint)),
    )
    .map((w) => w.painter)
    .whereType<TermBracketPainter>()
    .first;

void main() {
  testWidgets("a plain button's fill is its ground at rest", (tester) async {
    await _pump(
      tester,
      TermButton(
        label: const Text('cancel'),
        onPressed: () {},
        style: TermStyle.from(backgroundColor: _ground),
      ),
    );
    final p = _painter(tester, find.byType(TermButton));
    expect(p.fillAmount, 1.0);
    expect(p.fill, _ground);
  });

  testWidgets('without a fill, the ground waits for a press', (tester) async {
    await _pump(
      tester,
      TermButton(label: const Text('cancel'), onPressed: () {}),
    );
    expect(_painter(tester, find.byType(TermButton)).fillAmount, 0.0);
  });

  testWidgets("a split button's fill is its ground at rest", (tester) async {
    await _pump(
      tester,
      TermSplitButton(
        label: const Text('rerun'),
        onPressed: () {},
        actions: [RawSplitAction(label: 'rerun failed', onPressed: () {})],
        style: TermStyle.from(backgroundColor: _ground),
      ),
    );
    final p = _painter(tester, find.byType(TermSplitButton));
    expect(p.fillAmount, 1.0);
    expect(p.fill, _ground);
  });
}
