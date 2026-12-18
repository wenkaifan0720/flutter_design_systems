// Details and Comments: across a phone, as iOS sets the control under a bar;
// in a wide pane at its segments' width, centred, as iPadOS sets one in
// content.
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_cupertino/stint_cupertino.dart';

Future<Rect> _segments(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StintCupertino(
      launch: StintLaunch.fromUri(
        Uri.parse('https://stint.example/?page=detail'),
      ),
      repository: StintRepository(),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getRect(
    find.byType(CupertinoSlidingSegmentedControl<TaskView>),
  );
}

void main() {
  testWidgets('a phone spans the control across the screen', (tester) async {
    final r = await _segments(tester, 390);
    expect(r.left, 16);
    expect(r.right, 390 - 16);
  });

  testWidgets('a wide pane sets it at its own width, centred', (tester) async {
    final r = await _segments(tester, 1440);
    final pane = tester.getRect(find.byType(SingleChildScrollView).last);
    expect(r.width, lessThan(pane.width / 2));
    expect(r.center.dx, closeTo(pane.center.dx, 0.5));
  });
}
