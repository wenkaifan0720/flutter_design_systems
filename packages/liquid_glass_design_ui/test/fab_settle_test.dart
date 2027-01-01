import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A floating button's actions are its own size's share, and it comes to rest at once: after a tap it goes straight back to its size, the
// actions coming and going swell it a little, once and round its middle, and Ice not at all.
void main() {
  SceneBinding.instance;
  const view = Size(240, 320), k = 2.0;
  const page = Color(0xFFF2F2F7);

  Widget fab({required bool desk, double? diameter, GlassStyle? style}) {
    final part = GlassFab(
      diameter: diameter,
      semanticLabel: 'New',
      icon: const Icon(IconData(0x41)),
      actions: [
        for (final name in ['Photo', 'Note'])
          GlassFabAction(
            icon: const Icon(IconData(0x42)),
            label: name,
            onPressed: () {},
          ),
      ],
    );
    return MediaQuery(
      data: const MediaQueryData(size: view, devicePixelRatio: k),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RawPlatformScope(
          platform: desk ? TargetPlatform.macOS : TargetPlatform.iOS,
          child: GlassScope(
            style: style,
            child: ColoredBox(
              color: page,
              child: Align(
                alignment: const Alignment(0, .5),
                child: desk
                    ? GlassSizes.desktop(child: part)
                    : GlassSizes.touch(child: part),
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final (desk, diameter, button, action) in [
    (false, null, 56.0, 48.0),
    (true, null, 36.0, 28.0),
    (false, 64.0, 64.0, 64 * 48 / 56),
    (true, 44.0, 44.0, 44 * 28 / 36),
  ]) {
    testWidgets(
      'its actions follow its size: ${action.toStringAsFixed(1)} beside $button, ${desk ? "a Mac's" : "a finger's"} sizes',
      (t) async {
        await t.pumpWidget(fab(desk: desk, diameter: diameter));
        await t.tap(find.byType(GlassFab));
        await t.pumpAndSettle();
        final pieces = find.byType(GlassButton);
        expect(t.getSize(pieces.at(0)), Size.square(button));
        for (final i in [1, 2]) {
          expect(t.getSize(pieces.at(i)).width, closeTo(action, .01));
          expect(
            t.getSize(find.byType(Icon).at(i)).width,
            closeTo(action / 2, .01),
            reason: 'its icon is half as large',
          );
        }
        final gap =
            t.getRect(pieces.at(0)).top - t.getRect(pieces.at(1)).bottom;
        expect(gap, closeTo(12 * button / (desk ? 36 : 56), .01));
      },
    );
  }

  // Where the glass is along a row, or a column, through the button: the first and the last pixel that differ from the page.
  (double, double) run(
    Seen seen,
    double at,
    double from,
    double to, {
    bool row = true,
  }) {
    var first = -1, last = -1;
    for (var i = (from * k).round(); i < (to * k).round(); i++) {
      final c = row
          ? seen.colour(Offset(i.toDouble(), at * k))
          : seen.colour(Offset(at * k, i.toDouble()));
      final away =
          (c[0] - 0xF2).abs() + (c[1] - 0xF2).abs() + (c[2] - 0xF7).abs();
      if (away < 45) continue;
      if (first < 0) first = i;
      last = i;
    }
    return (first / k, (last + 1) / k);
  }

  for (final (desk, kind) in [
    (false, PointerDeviceKind.touch),
    (true, PointerDeviceKind.mouse),
  ]) {
    for (final (name, style) in [
      ('Default', null),
      ('Soap bubble', GlassStyle.soapBubble),
      ('Ice', GlassStyle.ice),
    ]) {
      testWidgets(
        'it settles once, round its middle, opening and closing: $name, ${desk ? "a mouse on a Mac" : "a finger"}',
        (t) async {
          await ready(t, size: view);
          t.view
            ..devicePixelRatio = k
            ..physicalSize = view * k;
          await t.pumpWidget(fab(desk: desk, style: style));
          await t.pumpAndSettle();
          final box = t.getRect(find.byType(GlassButton).first);
          // How wide the button's glass is at its widest, and where its middle is.
          Future<(double, Offset)> measure() async {
            final seen = await see(t);
            var wide = 0.0, x = 0.0;
            for (var dy = -12.0; dy <= 12; dy += .5) {
              final (l, r) = run(
                seen,
                box.center.dy + dy,
                box.left - 20,
                box.right + 20,
              );
              if (r - l > wide) {
                wide = r - l;
                x = (l + r) / 2;
              }
            }
            final (_, bottom) = run(
              seen,
              box.center.dx,
              box.center.dy,
              box.bottom + 20,
              row: false,
            );
            return (wide, Offset(x, bottom - wide / 2));
          }

          final (rest, middle) = await measure();
          for (final what in ['opening', 'closing']) {
            final g = await t.startGesture(box.center, kind: kind);
            await t.pump(const Duration(milliseconds: 96));
            await g.up();
            final sizes = <double>[];
            for (var f = 0; f < 60; f++) {
              await t.pump(const Duration(milliseconds: 16));
              final (wide, at) = await measure();
              sizes.add(wide);
              expect(
                wide,
                greaterThan(rest - .5),
                reason: '$what, frame $f: $wide across, under its $rest',
              );
              expect(
                (at - middle).distance,
                lessThan(.75),
                reason: '$what, frame $f: its middle moved to $at from $middle',
              );
              if (style == GlassStyle.ice) {
                expect(
                  wide,
                  lessThan(rest + .5),
                  reason: '$what, frame $f: Ice swelled to $wide',
                );
              }
            }
            // A swell: up by more than three quarters of a point from the least so far, then down again by as much.
            var swells = 0, least = sizes.first, most = double.negativeInfinity;
            for (final s in sizes) {
              if (most.isFinite) {
                most = s > most ? s : most;
                if (s < most - .75) {
                  swells++;
                  most = double.negativeInfinity;
                  least = s;
                }
              } else if (s > least + .75) {
                most = s;
              } else {
                least = s < least ? s : least;
              }
            }
            expect(swells, lessThanOrEqualTo(1), reason: '$what: $sizes');
            expect(sizes.last, closeTo(rest, .5), reason: '$what: at rest');
            await t.pumpAndSettle();
          }
        },
      );
    }
  }
}
