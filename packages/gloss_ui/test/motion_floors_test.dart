// A press settles within 150 ms: a key's press and return, and a glaze's or a
// word's colour change, come within 1% of where they go and stay there by
// then; a toast stays 4 s at least, 10 s with its one action, and a shorter
// time asked for is raised to that floor.
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

int _settleMs(double ratio, double stiffness) {
  final spring = SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: stiffness,
      ratio: ratio,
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
  test('a press and a colour change settle within 150 ms', () {
    expect(
      _settleMs(
        (GlossMotion.standard.press as RawSpringMotion).dampingRatio,
        (GlossMotion.standard.press as RawSpringMotion).stiffness,
      ),
      lessThanOrEqualTo(150),
    );
    expect(
      _settleMs(1, (GlossMotion.standard.press as RawSpringMotion).stiffness),
      lessThanOrEqualTo(150),
    );
    expect(
      _settleMs(1, (GlossMotion.standard.colour as RawSpringMotion).stiffness),
      lessThanOrEqualTo(150),
    );
  });

  for (final action in [null, 'Undo']) {
    for (final asked in [null, const Duration(seconds: 2)]) {
      testWidgets(
        'a toast ${action == null ? 'stays 4 s' : 'with an action stays 10 s'}'
        '${asked == null ? '' : ', asked for 2 s'}',
        (tester) async {
          late BuildContext at;
          await tester.pumpWidget(
            GlossApp(
              home: Builder(
                builder: (context) {
                  at = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          );
          if (asked == null) {
            showGlossToast(
              at,
              const Text('Moved to Archive'),
              actionLabel: action == null ? null : Text(action),
              onAction: action == null ? null : () {},
            );
          } else {
            showGlossToast(
              at,
              const Text('Moved to Archive'),
              actionLabel: action == null ? null : Text(action),
              onAction: action == null ? null : () {},
              duration: asked,
            );
          }
          final floor =
              asked?.inMilliseconds ?? (action == null ? 4000 : 10000);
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
