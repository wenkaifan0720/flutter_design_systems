// A key that takes no press reads as one in both modes, on the panel and on
// a plate: its legend stays legible on its face, but well apart from a live
// key's.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

double _lum(int r, int g, int b) {
  double ch(int v) {
    final c = v / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b);
}

double _ratio(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

List<Widget> _keys(String on) => [
  StudioButton.lit(Text('Live $on'), onPressed: () {}),
  StudioButton.lit(Text('Off $on'), onPressed: null),
  StudioButton(Text('Plain $on'), onPressed: () {}),
  StudioButton(Text('Dead $on'), onPressed: null),
  StudioIconButton(
    key: ValueKey(on),
    icon: const StudioGlyph(RawGlyph.chevronStart),
    tooltip: 'Back',
    onPressed: null,
  ),
];

void main() {
  for (final night in [false, true]) {
    testWidgets('a key that takes no press, ${night ? 'dark' : 'light'}', (
      tester,
    ) async {
      final shot = GlobalKey();
      await tester.binding.setSurfaceSize(const Size(900, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        StudioApp(
          theme: night ? StudioThemeData.dark() : StudioThemeData.light(),
          home: Center(
            child: RepaintBoundary(
              key: shot,
              // On the panel, as keys stand (a key that takes no press is
              // drawn see-through), and on a dialog's plate.
              child: Builder(
                builder: (context) => ColoredBox(
                  color: StudioTheme.of(context).colors.panel,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 32,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 16,
                          children: _keys('panel'),
                        ),
                        SizedBox(
                          width: 300,
                          child: StudioDialog(
                            title: const Text('Plate'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 16,
                              children: _keys('plate'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const scale = 2.0;
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(shot));
      final origin = tester.getTopLeft(find.byKey(shot));
      final (bytes, width) = (await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: scale);
        final data = await image.toByteData();
        final w = image.width;
        image.dispose();
        return (data!, w);
      }))!;
      double at(double x, double y) {
        final px = ((x - origin.dx) * scale).round();
        final py = ((y - origin.dy) * scale).round();
        final i = (py * width + px) * 4;
        return _lum(
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      // The ink inside [ink] furthest from the face of [key], read at the
      // key's middle row near its end.
      double contrast(Finder key, Finder ink) {
        final k = tester.getRect(key);
        final face = at(k.right - 6, k.center.dy);
        final r = tester.getRect(ink);
        var best = 1.0;
        for (var y = r.top; y < r.bottom; y += 0.5) {
          for (var x = r.left; x < r.right; x += 0.5) {
            best = math.max(best, _ratio(face, at(x, y)));
          }
        }
        return best;
      }

      double word(String w, Type kind) => contrast(
        find.ancestor(of: find.text(w), matching: find.byType(kind)).first,
        find.text(w),
      );

      for (final on in ['panel', 'plate']) {
        final live = word('Live $on', StudioButton);
        final off = word('Off $on', StudioButton);
        final plain = word('Plain $on', StudioButton);
        final dead = word('Dead $on', StudioButton);
        final glyph = contrast(
          find.byKey(ValueKey(on)),
          find.descendant(
            of: find.byKey(ValueKey(on)),
            matching: find.byType(StudioGlyph),
          ),
        );
        // ignore: avoid_print
        print(
          'DBG ${night ? 'dark' : 'light'} $on live $live off $off plain $plain dead $dead glyph $glyph',
        );
        expect(off, inInclusiveRange(2.0, 3.5), reason: 'off on the $on');
        expect(dead, inInclusiveRange(2.0, 3.5), reason: 'dead on the $on');
        expect(glyph, inInclusiveRange(2.0, 3.5), reason: 'glyph on the $on');
        expect(live, greaterThan(off * 1.5), reason: 'live on the $on');
        expect(plain, greaterThan(dead * 1.5), reason: 'plain on the $on');
      }
    });
  }
}
