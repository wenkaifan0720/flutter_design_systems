// A press and a control's change (a check, a thumb, a colour) settle within
// 150 ms (to 1% of their travel), so a frequent control never lags a
// finger. A toast stays 4 s, or 10 s with an action, time to reach its key;
// persist keeps one until it is dismissed.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final (name, token) in [
    ('a press', ClayMotion.standard.pressSpring),
    ("a check's fill", ClayMotion.standard.colorSpring),
    ("a thumb's slide", ClayMotion.standard.slideSpring),
  ]) {
    test('$name settles within 150 ms', () {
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
      ClayApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const ClayScreen(body: SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return at;
  }

  testWidgets('a toast stays 4 s', (tester) async {
    showClayToast(await page(tester), 'Saved');
    await tester.pump(const Duration(milliseconds: 3800));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('one with an action stays 10 s', (tester) async {
    showClayToast(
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
    final toast = showClayToast(await page(tester), 'Offline', persist: true);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Offline'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsNothing);
  });
}
