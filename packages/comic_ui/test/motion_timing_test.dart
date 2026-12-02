// A press lands, and a control turns to its new state, within 150 ms, so a frequent control never lags a finger; a
// segmented thumb's spring settles in that time too (to 1% of its travel). A toast stays 4 s, a snack bar with an
// action 10 s, time to reach its key.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a press and a change of state land within 150 ms', () {
    const motion = ComicMotion();
    expect(motion.press, lessThanOrEqualTo(const Duration(milliseconds: 150)));
    expect(motion.state, lessThanOrEqualTo(const Duration(milliseconds: 150)));
  });

  test("a segmented thumb's spring settles within 150 ms", () {
    // moves.dart's thumb: critically damped at 2000.
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 2000,
      ratio: 1,
    );
    final s = SpringSimulation(spring, 0, 1, 0);
    for (var ms = 150; ms <= 600; ms += 10) {
      expect((s.x(ms / 1000) - 1).abs(), lessThan(0.01), reason: '${ms}ms');
    }
  });

  Future<BuildContext> page(WidgetTester tester) async {
    late BuildContext at;
    await tester.pumpWidget(
      ComicApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const ComicScaffold(body: SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return at;
  }

  testWidgets('a toast stays 4 s', (tester) async {
    showComicToast(await page(tester), 'Saved');
    await tester.pump(const Duration(milliseconds: 3800));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a snack bar with an action stays 10 s', (tester) async {
    showComicSnackBar(
      await page(tester),
      'Removed',
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pump(const Duration(milliseconds: 9800));
    expect(find.text('Removed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsNothing);
  });

  testWidgets('a plain snack bar stays 4 s', (tester) async {
    showComicSnackBar(await page(tester), 'Copied');
    await tester.pump(const Duration(milliseconds: 3800));
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Copied'), findsNothing);
  });
}
