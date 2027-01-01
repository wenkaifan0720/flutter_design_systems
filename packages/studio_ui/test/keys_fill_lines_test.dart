// Keys that need two lines leave no empty channel beside them.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('each line of a segmented button fills its channel', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const names = ['To do', 'In work', 'Needs you', 'Done'];
    await tester.pumpWidget(
      StudioApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: StudioSegmentedButton<int>(
            segments: [
              for (final (i, name) in names.indexed)
                StudioSegment(value: i, label: Text(name)),
            ],
            value: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bank = tester.getRect(find.byType(StudioSegmentedButton<int>));
    final lines = <double, Rect>{};
    for (final name in names) {
      final key = tester.getRect(
        find.ancestor(
          of: find.text(name),
          matching: find.byType(AnimatedStudioSurface),
        ),
      );
      lines.update(
        key.top,
        (line) => line.expandToInclude(key),
        ifAbsent: () => key,
      );
    }
    expect(lines.length, greaterThan(1));
    for (final line in lines.values) {
      expect(line.left - bank.left, moreOrLessEquals(bank.right - line.right));
    }
  });
}
