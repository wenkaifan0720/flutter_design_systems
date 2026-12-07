import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart' show RawListDetail;
import 'package:stint_core/stint_core.dart';
import 'package:stint_sketch/stint_sketch.dart';

void main() {
  testWidgets('Tasks builds the rows in view and the rest as they scroll in', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = StintRepository();
    await tester.pumpWidget(
      StintSketch(
        launch: StintLaunch.fromUri(Uri.parse('/?page=tasks')),
        repository: repo,
      ),
    );
    await tester.pumpAndSettle();
    final rows = (StintController(repo)..data = repo.snapshot).visible;
    final list = find.byType(RawListDetail<String>);
    Finder row(Task task) => find.descendant(
      of: list,
      matching: find.byKey(ValueKey('task-frame-row-${task.id}')),
    );
    final built = rows.where((t) => row(t).evaluate().isNotEmpty).length;
    expect(rows.length, 30);
    expect(built, inInclusiveRange(1, 12), reason: '$built rows built');
    final scroll = tester.state<ScrollableState>(
      find
          .ancestor(of: row(rows.first), matching: find.byType(Scrollable))
          .first,
    );
    await tester.scrollUntilVisible(
      row(rows.last),
      400,
      scrollable: find.byElementPredicate(
        (element) => element == scroll.context,
      ),
    );
    expect(row(rows.last), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
