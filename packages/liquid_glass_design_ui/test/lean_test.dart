import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass that comes out of a neighbour leans it over and back, as far as Apple's container does: the far end of the neighbour, on a black
// page, frame by frame (spacing 40, a 48 pt circle 10 pt away: 8.3 pt from a 48 pt circle, 16.6 pt from a 200 x 50 capsule).
void main() {
  SceneBinding.instance;
  testWidgets('a newcomer leans its neighbour over as far as Apple\'s does', (
    t,
  ) async {
    await ready(t, size: const Size(440, 956));
    var shown = false;
    const hosts = [120.0, 200.0, 280.0, 360.0, 48.0],
        ys = [100.0, 250.0, 400.0, 550.0, 700.0];
    late StateSetter again;
    Widget at(double x, double y, double w, double h, {bool? on}) => Positioned(
      left: x,
      top: y,
      width: w,
      height: h,
      child: Glass(shown: on ?? true, child: const SizedBox.expand()),
    );
    await t.pumpWidget(
      stage(
        StatefulBuilder(
          builder: (context, set) {
            again = set;
            return SizedBox(
              width: 440,
              height: 956,
              child: GlassGroup(
                spacing: 40,
                child: Stack(
                  children: [
                    for (final (i, w) in hosts.indexed) ...[
                      at(20, ys[i], w, w == 48 ? 48 : 50),
                      at(
                        20 + w + 10,
                        ys[i] + (w == 48 ? 0 : 1),
                        48,
                        48,
                        on: shown,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
        color: const Color(0xFF000000),
      ),
    );
    await t.pump();
    await t.pumpAndSettle();
    again(() => shown = true);
    final rows = <List<double>>[];
    for (var i = 0; i < 90; i++) {
      final s = await see(t), px = s.rgba, w = s.width;
      double far(int y) {
        // first crossing, from the left, of half way between the page and the glass on this row
        double tone(int x) => px[(y * w + x) * 4].toDouble();
        var top = 0.0;
        for (var x = 0; x < w; x++) {
          if (tone(x) > top) top = tone(x);
        }
        final half = top / 2;
        for (var x = 1; x < w; x++) {
          if (tone(x) > half) {
            return x - (tone(x) - half) / (tone(x) - tone(x - 1)) + .5;
          }
        }
        return double.nan;
      }

      double end(int y) {
        double tone(int x) => px[(y * w + x) * 4].toDouble();
        var top = 0.0;
        for (var x = 0; x < w; x++) {
          if (tone(x) > top) top = tone(x);
        }
        final half = top / 2;
        for (var x = w - 2; x > 0; x--) {
          if (tone(x) > half) {
            return x + (tone(x) - half) / (tone(x) - tone(x + 1)) + .5;
          }
        }
        return double.nan;
      }

      rows.add([
        for (final y in ys)
          for (final v in [far((y + 25).round()), end((y + 25).round())])
            v.isFinite ? v : -1,
      ]);
    }
    double lean(int row) =>
        rows.map((r) => r[2 * row] - 20).reduce((a, b) => a > b ? a : b);
    expect(lean(4), closeTo(8.3, 1), reason: 'Apple: a 48 pt circle');
    expect(lean(1), closeTo(16.6, 1), reason: 'Apple: a 200 x 50 capsule');
  });
}
