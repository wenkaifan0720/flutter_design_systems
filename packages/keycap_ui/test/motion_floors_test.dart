// A press settles within 150 ms: a key going down, coming back up, a latch
// and a colour change come within 1% of where they go and stay there by then;
// a toast stays 4 s by default, 10 s with its one action, as long as it is
// asked for when given a time, and until it is closed with persist.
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
      const m = KeycapMotion.standard;
      for (final s in [m.press, m.release, m.latch, m.colour]) {
        expect(_settleMs(KeycapMotion.springOf(s)), lessThanOrEqualTo(150));
      }
    },
  );

  for (final action in [null, 'Undo']) {
    for (final asked in [null, const Duration(seconds: 2)]) {
      final stays = asked?.inMilliseconds ?? (action == null ? 4000 : 10000);
      testWidgets('a toast${action == null ? '' : ' with an action'} stays '
          '${stays ~/ 1000} s${asked == null ? '' : ' when asked for 2 s'}', (
        tester,
      ) async {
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
        showKeycapToast(
          at,
          const Text('Moved to Archive'),
          actionLabel: action == null ? null : Text(action),
          onAction: action == null ? null : () {},
          duration: asked,
        );
        await tester.pump();
        await tester.pump(Duration(milliseconds: stays - 100));
        expect(find.text('Moved to Archive'), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Moved to Archive'), findsNothing);
      });
    }
  }

  testWidgets('a toast with persist stays until it is closed', (tester) async {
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
    final toast = showKeycapToast(
      at,
      const Text('Moved to Archive'),
      persist: true,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Moved to Archive'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Moved to Archive'), findsNothing);
  });
}
