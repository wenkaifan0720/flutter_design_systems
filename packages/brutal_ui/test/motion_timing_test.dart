// A press and a control's change (a check, a thumb, a colour) settle within
// 150 ms (to 1% of their travel), so a frequent control never lags a
// finger. A toast stays 4 s, or 10 s with an action, time to reach its key;
// persist keeps one until it is dismissed.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final (name, motion) in [
    ('a press and its release', BrutalMotion.standard.press),
    ("a colour's change", BrutalMotion.standard.color),
    ("a thumb's, an indicator's or a check's move", BrutalMotion.standard.move),
  ]) {
    test('$name settles within 150 ms', () {
      final (:dampingRatio, :stiffness) = brutalSpringOf(motion);
      final spring = const RawMotionPolicy().spatial(
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      );
      final s = SpringSimulation(spring, 0, 1, 0);
      for (var ms = 150; ms <= 600; ms += 10) {
        expect((s.x(ms / 1000) - 1).abs(), lessThan(0.01), reason: '${ms}ms');
      }
    });
  }

  test('a timed token runs as a spring that settles in its time', () {
    const timed = RawMotion.timed(duration: Duration(milliseconds: 200));
    final (:dampingRatio, :stiffness) = brutalSpringOf(timed);
    final s = SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: dampingRatio,
      ),
      0,
      1,
      0,
    );
    expect((s.x(0.2) - 1).abs(), lessThan(0.011));
    expect((s.x(0.1) - 1).abs(), greaterThan(0.01));
  });

  testWidgets('motion off lands a press at once', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      BrutalApp(
        theme: BrutalThemeData.light().copyWith(motion: BrutalMotion.off),
        home: BrutalScreen(
          body: Center(
            child: BrutalButton.filled(
              onPressed: () => pressed++,
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final at = tester.getCenter(find.byType(BrutalButton));
    final gesture = await tester.startGesture(at);
    await tester.pump();
    // Nothing is left to animate one frame after the press.
    expect(tester.hasRunningAnimations, isFalse);
    await gesture.up();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(pressed, 1);
  });

  Future<BuildContext> page(WidgetTester tester) async {
    late BuildContext at;
    await tester.pumpWidget(
      BrutalApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const BrutalScreen(body: SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return at;
  }

  testWidgets('a toast stays 4 s', (tester) async {
    showBrutalToast(await page(tester), 'Saved');
    await tester.pump(const Duration(milliseconds: 3800));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('one with an action stays 10 s', (tester) async {
    showBrutalToast(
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

  testWidgets('persist keeps it until it is dismissed', (tester) async {
    final toast = showBrutalToast(await page(tester), 'Offline', persist: true);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Offline'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsNothing);
  });
}
