// Fluent2SwipeActions settles a slow swipe open past 40% of its panes'
// width, as Fluent opens a row (ui_core's RawSwipeActions.openFraction);
// short of it, the row settles shut. A fling still settles the way it was
// flung.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// A 300 px row with two trailing panes: 160 px of acts.
Widget _row() => Fluent2App(
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      child: Fluent2SwipeActions(
        trailing: [
          Fluent2SwipeAction(
            label: 'Delete',
            icon: const SizedBox.square(dimension: 20),
            tone: Fluent2Tone.danger,
            onPressed: () {},
          ),
          Fluent2SwipeAction(
            label: 'Archive',
            icon: const SizedBox.square(dimension: 20),
            onPressed: () {},
          ),
        ],
        child: const SizedBox(height: 60, child: Text('Message')),
      ),
    ),
  ),
);

double _left(WidgetTester tester) => tester.getTopLeft(find.text('Message')).dx;

// Drags the row toward the start slowly (no fling), lets go, and gives how
// far it stood moved when let go.
Future<double> _slowSwipe(WidgetTester tester, double by) async {
  final rest = _left(tester);
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Message')),
  );
  for (var moved = 0.0; moved < by; moved += 10) {
    await gesture.moveBy(const Offset(-10, 0));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final at = _left(tester) - rest;
  await gesture.up();
  await tester.pumpAndSettle();
  return at;
}

void main() {
  testWidgets("a slow swipe past 40% of the panes' width opens the row", (
    tester,
  ) async {
    await tester.pumpWidget(_row());
    final rest = _left(tester);
    expect(await _slowSwipe(tester, 70), inExclusiveRange(-80, -64));
    expect(_left(tester), rest - 160, reason: 'past 64 px of 160: open');
  });

  testWidgets('short of 40%, the row settles shut', (tester) async {
    await tester.pumpWidget(_row());
    final rest = _left(tester);
    expect(await _slowSwipe(tester, 50), greaterThan(-64));
    expect(_left(tester), rest, reason: 'short of 64 px of 160: shut');
  });
}
