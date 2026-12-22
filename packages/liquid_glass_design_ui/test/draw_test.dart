import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _page = Color(0xFFC04020);

Widget _on(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: GlassScope(
    child: Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: _page)),
        child,
      ],
    ),
  ),
);

// How far the colour at [at] is from the page's.
int _apart(Seen seen, Offset at) {
  final c = seen.colour(at);
  return [
    (c[0] - 0xC0).abs(),
    (c[1] - 0x40).abs(),
    (c[2] - 0x20).abs(),
  ].reduce((a, b) => a > b ? a : b);
}

void main() {
  SceneBinding.instance;

  testWidgets('every look is drawn, inside its outline and nowhere else', (
    t,
  ) async {
    await ready(t);
    for (final kind in GlassKind.values) {
      for (final brightness in Brightness.values) {
        for (final tint in [
          null,
          const Color(0xFF0066FF),
          const Color(0x80808080),
        ]) {
          final what = '$kind $brightness $tint';
          await t.pumpWidget(
            _on(
              Center(
                child: Glass(
                  kind: kind,
                  brightness: brightness,
                  tint: tint,
                  child: const SizedBox(width: 200, height: 50),
                ),
              ),
            ),
          );
          final seen = await see(t);
          expect(
            _apart(seen, const Offset(220, 240)),
            greaterThan(6),
            reason: what,
          );
          expect(_apart(seen, const Offset(40, 40)), 0, reason: what);
        }
      }
    }
  });

  testWidgets(
    'every piece of a group is drawn, also while glass comes and goes',
    (t) async {
      await ready(t, size: const Size(640, 90));
      for (final kind in GlassKind.values) {
        for (final brightness in Brightness.values) {
          for (final tint in [null, const Color(0xFF0066FF)]) {
            Widget page({required bool shown}) => _on(
              GlassGroup(
                spacing: 40,
                child: Stack(
                  children: [
                    for (var i = 0; i < 10; i++)
                      Positioned(
                        left: 20.0 + 60 * i,
                        top: 20,
                        child: Glass(
                          kind: kind,
                          brightness: brightness,
                          tint: i.isOdd ? tint : null,
                          shown: i == 0 || shown,
                          child: const SizedBox(width: 50, height: 50),
                        ),
                      ),
                  ],
                ),
              ),
            );
            int drawn(Seen seen) => [
              for (var i = 0; i < 10; i++)
                _apart(seen, Offset(45.0 + 60 * i, 45)),
            ].where((v) => v > 6).length;
            final what = '$kind $brightness $tint';
            await t.pumpWidget(page(shown: false));
            expect(drawn(await see(t)), 1, reason: what);
            await t.pumpWidget(page(shown: true));
            for (var i = 0; i < 12; i++) {
              expect(
                _apart(
                  await see(t, const Duration(milliseconds: 100)),
                  const Offset(45, 45),
                ),
                greaterThan(6),
                reason: '$what, frame $i',
              );
            }
            await t.pumpAndSettle();
            expect(drawn(await see(t)), 10, reason: what);
            await t.pumpWidget(page(shown: false));
            await t.pumpAndSettle();
            expect(drawn(await see(t)), 1, reason: what);
            await t.pumpWidget(const SizedBox());
          }
        }
      }
    },
  );
}
