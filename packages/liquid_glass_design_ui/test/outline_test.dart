import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _gap = 12.0, _size = 48.0;

// A row of three round panes on black, in a group or each by itself, as it looks at rest.
Future<Seen> _row(
  WidgetTester t,
  double? spacing, {
  GlassKind kind = GlassKind.regular,
  bool opened = false,
}) async {
  Widget page({required bool shown}) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        for (var i = 0; i < 3; i++)
          Glass(
            kind: kind,
            brightness: Brightness.light,
            shown: i == 2 || shown,
            child: const SizedBox.square(dimension: _size),
          ),
      ],
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFF000000))),
            Center(
              child: spacing == null
                  ? row
                  : GlassGroup(spacing: spacing, child: row),
            ),
          ],
        ),
      ),
    );
  }

  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(page(shown: !opened));
  if (opened) {
    await t.pumpWidget(page(shown: true));
    await t.pumpAndSettle();
  }
  return see(t);
}

void main() {
  SceneBinding.instance;

  testWidgets(
    'glass keeps its shape in a group with gaps as wide as the spacing',
    (t) async {
      await ready(t);
      t.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(720, 300);
      bool glass(Seen s, int x, int y) => s.at(Offset(x + .5, y + .5)) > 16;
      int count(bool Function(int x, int y) test) {
        var n = 0;
        for (var y = 0; y < 300; y++) {
          for (var x = 0; x < 720; x++) {
            if (test(x, y)) n++;
          }
        }
        return n;
      }

      // How many pixels are glass in one and page in the other.
      int moved(Seen a, Seen b) =>
          count((x, y) => glass(a, x, y) != glass(b, x, y));

      for (final kind in GlassKind.values) {
        final alone = await _row(t, null, kind: kind);
        expect(
          count((x, y) => glass(alone, x, y)),
          closeTo(3 * 3.1416 * 72 * 72, 900),
          reason: 'three circles are seen',
        );
        expect(moved(alone, await _row(t, _gap, kind: kind)), lessThan(60));
        expect(
          moved(alone, await _row(t, _gap, kind: kind, opened: true)),
          lessThan(60),
          reason: 'also after two of them have come',
        );
        expect(
          moved(alone, await _row(t, 20, kind: kind)),
          greaterThan(400),
          reason: 'closer than the spacing they reach for each other',
        );
      }
    },
  );
}
