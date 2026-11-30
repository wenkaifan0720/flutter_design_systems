// A press settles within 150 ms: a key going down, coming back up, a latch
// and a colour change come within 1% of where they go and stay there by then;
// a toast stays 4 s at least, 10 s with its one action, and a shorter time
// asked for is raised to that floor.
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

int _settleMs(({double dampingRatio, double stiffness}) s) {
  final spring = SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: s.stiffness,
      ratio: s.dampingRatio,
    ),
    0,
    1,
    0,
  );
  var last = 0;
  for (var ms = 0; ms <= 1000; ms++) {
    if ((spring.x(ms / 1000) - 1).abs() > 0.01) last = ms;
  }
  return last;
}

void main() {
  test(
    'a press, a return, a latch and a colour change settle within 150 ms',
    () {
      for (final s in [
        KeycapMotion.press,
        KeycapMotion.release,
        KeycapMotion.latch,
        KeycapMotion.colour,
      ]) {
        expect(_settleMs(s), lessThanOrEqualTo(150));
      }
    },
  );

  for (final action in [null, 'Undo']) {
    for (final asked in [null, const Duration(seconds: 2)]) {
      testWidgets(
        'a toast ${action == null ? 'stays 4 s' : 'with an action stays 10 s'}'
        '${asked == null ? '' : ', asked for 2 s'}',
        (tester) async {
          late BuildContext at;
          await tester.pumpWidget(
            KeycapApp(
              home: Builder(
                builder: (context) {
                  at = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          );
          if (asked == null) {
            showKeycapToast(
              at,
              'Moved to Archive',
              actionLabel: action,
              onAction: action == null ? null : () {},
            );
          } else {
            showKeycapToast(
              at,
              'Moved to Archive',
              actionLabel: action,
              onAction: action == null ? null : () {},
              duration: asked,
            );
          }
          final floor = action == null ? 4000 : 10000;
          await tester.pump();
          await tester.pump(Duration(milliseconds: floor - 100));
          expect(find.text('Moved to Archive'), findsOneWidget);
          await tester.pump(const Duration(seconds: 2));
          await tester.pumpAndSettle();
          expect(find.text('Moved to Archive'), findsNothing);
        },
      );
    }
  }
}
