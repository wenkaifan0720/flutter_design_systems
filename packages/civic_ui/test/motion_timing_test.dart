// A press and a control's change (a check, a thumb, a selection bar)
// settle within 150 ms (to 1% of their travel), so a frequent control never
// lags a finger. A toast stays 6 s, or 10 s with an action, time to reach
// it.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final (name, motion) in [
    ('press', CivicMotion.standard.press),
    ('change', CivicMotion.standard.state),
  ]) {
    final token = motion as RawSpringMotion;
    test("a control's $name settles within 150 ms", () {
      final spring = const RawMotionPolicy().spatial(
        dampingRatio: token.dampingRatio,
        stiffness: token.stiffness,
      );
      final s = SpringSimulation(spring, 0, 1, 0);
      for (var ms = 150; ms <= 600; ms += 10) {
        expect((s.x(ms / 1000) - 1).abs(), lessThan(0.01), reason: '${ms}ms');
      }
    });
  }

  Future<BuildContext> page(WidgetTester tester) async {
    late BuildContext at;
    await tester.pumpWidget(
      CivicApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const CivicScreen(body: SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return at;
  }

  testWidgets('a toast stays 6 s', (tester) async {
    CivicToast.show(await page(tester), 'Saved');
    await tester.pump(const Duration(milliseconds: 5800));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('one with an action stays 10 s', (tester) async {
    CivicToast.show(
      await page(tester),
      'Application withdrawn',
      actionLabel: 'Undo',
      onActionPressed: () {},
    );
    await tester.pump(const Duration(milliseconds: 9800));
    expect(find.text('Application withdrawn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Application withdrawn'), findsNothing);
  });
}
