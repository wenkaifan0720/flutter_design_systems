// The family's floors on motion: a press and its release settle within about
// 150 ms (a quick run of taps never lags), and a toast stays long enough to
// read (4 s) and, with an action, to reach (10 s), whatever duration it is
// given.
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

double _settled(({double dampingRatio, double stiffness}) s, double t) =>
    SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: s.stiffness,
        ratio: s.dampingRatio,
      ),
      0,
      1,
      0,
    ).x(t);

class _Shelf extends StatelessWidget {
  const _Shelf(this.duration, {this.action = false});

  final Duration duration;
  final bool action;

  @override
  Widget build(BuildContext context) => Center(
    child: LacquerButton(
      onPressed: () => showLacquerToast(
        context,
        'Moved to Finished',
        actionLabel: action ? 'Undo' : null,
        onAction: action ? () {} : null,
        duration: duration,
      ),
      child: const Text('Move'),
    ),
  );
}

void main() {
  for (final (name, spring) in [
    ('press', LacquerMotion.standard.pressSpring),
    ('release', LacquerMotion.standard.releaseSpring),
  ]) {
    test('the $name spring settles within 150 ms', () {
      expect(_settled(spring, 0.15), closeTo(1, 0.025));
    });
  }

  for (final action in [false, true]) {
    final least = Duration(seconds: action ? 10 : 4);
    testWidgets(
      'a toast${action ? ' with an action' : ''} given 1 s stays ${least.inSeconds} s',
      (tester) async {
        await tester.pumpWidget(
          LacquerApp(home: _Shelf(const Duration(seconds: 1), action: action)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(LacquerButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Moved to Finished'), findsOneWidget);
        await tester.pump(least - const Duration(milliseconds: 800));
        expect(find.text('Moved to Finished'), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Moved to Finished'), findsNothing);
      },
    );
  }
}
