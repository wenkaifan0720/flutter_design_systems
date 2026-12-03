// RawSwipeActions.openFraction: how far a slow swipe opens a side before
// letting go settles it open, as a share of its actions' resting width.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A 300 px row with two end actions: their resting width is 160 px.
Widget _row({double? openFraction}) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      child: openFraction == null
          ? RawSwipeActions(
              endActions: _actions,
              actionBuilder: _paint,
              child: _message,
            )
          : RawSwipeActions(
              openFraction: openFraction,
              endActions: _actions,
              actionBuilder: _paint,
              child: _message,
            ),
    ),
  ),
);

final _actions = [
  RawSwipeAction(label: 'Delete', onPressed: () {}),
  RawSwipeAction(label: 'Archive', onPressed: () {}),
];

Widget _paint(
  BuildContext context,
  RawSwipeAction action,
  RawSwipeActionDetails details,
) => Center(child: Text(action.label));

const _message = SizedBox(height: 60, child: Text('Message'));

double _rowLeft(WidgetTester tester) =>
    tester.getTopLeft(find.text('Message')).dx;

// Drags the row toward the start slowly (no fling), lets go, and gives where
// it stood when let go.
Future<double> _slowSwipe(WidgetTester tester, double by) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Message')),
  );
  for (var moved = 0.0; moved < by; moved += 10) {
    await gesture.moveBy(const Offset(-10, 0));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final at = _rowLeft(tester);
  await gesture.up();
  await tester.pumpAndSettle();
  return at;
}

void main() {
  testWidgets('by default a side settles open from half its actions\' width', (
    tester,
  ) async {
    await tester.pumpWidget(_row());
    expect(await _slowSwipe(tester, 90), inExclusiveRange(-80, -64));
    expect(_rowLeft(tester), 0, reason: 'short of 80 px: closed');
    expect(await _slowSwipe(tester, 110), lessThan(-80));
    expect(_rowLeft(tester), -160, reason: 'past 80 px: open');
  });

  testWidgets('openFraction 0.4 settles a side open past 40% of its actions\' '
      'width', (tester) async {
    await tester.pumpWidget(_row(openFraction: 0.4));
    expect(await _slowSwipe(tester, 70), greaterThan(-64));
    expect(_rowLeft(tester), 0, reason: 'short of 64 px: closed');
    expect(await _slowSwipe(tester, 90), inExclusiveRange(-80, -64));
    expect(_rowLeft(tester), -160, reason: 'past 64 px: open');
  });

  test('openFraction is a share, 0 to 1', () {
    expect(
      () => RawSwipeActions(
        openFraction: 1.5,
        actionBuilder: _paint,
        child: _message,
      ),
      throwsAssertionError,
    );
  });

  test('it shows in the diagnostics when it is not the default', () {
    String describe(RawSwipeActions w) => w.toDiagnosticsNode().toStringDeep();
    expect(
      describe(
        const RawSwipeActions(
          openFraction: 0.4,
          actionBuilder: _paint,
          child: _message,
        ),
      ),
      contains('openFraction: 0.4'),
    );
    expect(
      describe(const RawSwipeActions(actionBuilder: _paint, child: _message)),
      isNot(contains('openFraction')),
    );
  });
}
