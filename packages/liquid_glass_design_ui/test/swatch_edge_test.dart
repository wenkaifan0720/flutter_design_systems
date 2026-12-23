import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A colour well and a picker's swatches can be told from the page they stand on, whatever their colour.
void main() {
  SceneBinding.instance;
  const black = Color(0xFF000000), white = Color(0xFFFFFFFF);

  Future<Seen> show(WidgetTester t, Color page, Widget part) async {
    await ready(t, size: const Size(440, 900));
    await t.pumpWidget(
      stage(
        Overlay.wrap(child: Center(child: part)),
        color: page,
        brightness: page == black ? Brightness.dark : Brightness.light,
        size: const Size(440, 900),
      ),
    );
    await t.pumpAndSettle();
    return see(t);
  }

  GlassColorWell well(Color colour) =>
      GlassColorWell(value: colour, onChanged: (_) {}, semanticLabel: 'Colour');

  for (final (name, page, other) in [
    ('black in the dark', black, white),
    ('white in the light', white, black),
  ]) {
    testWidgets('a well of the page\'s own colour has an edge: $name', (
      t,
    ) async {
      final seen = await show(t, page, well(page));
      final middle = t.getCenter(find.byType(GlassColorWell));
      final ground = seen.at(const Offset(4, 4));
      expect(seen.at(middle), ground);
      expect(
        (seen.at(middle + const Offset(0, 8)) - ground).abs(),
        greaterThan(30),
      );
    });

    testWidgets('and so have the picker\'s swatches: $name', (t) async {
      final seen = await show(
        t,
        page,
        SizedBox(
          width: 386,
          child: GlassColorPicker(
            value: page,
            onChanged: (_) {},
            saved: [page, other],
          ),
        ),
      );
      final ground = seen.at(const Offset(4, 4)),
          saved = t.getRect(
            find.bySemanticsLabel(page == black ? '#000000' : '#FFFFFF').last,
          );
      expect(seen.at(saved.center), ground);
      // Its line may lie across two rows of pixels.
      expect(
        [0.0, 1.0].fold(
          0.0,
          (sum, y) =>
              sum + (seen.at(saved.topCenter + Offset(0, y)) - ground).abs(),
        ),
        greaterThan(30),
        reason: 'the saved colour',
      );
      // The chosen colour's swatch is before them.
      final right = t
          .getRect(
            find.byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  '${w.painter.runtimeType}' == '_ChosenPainter',
            ),
          )
          .right;
      expect(
        (seen.at(Offset(right - .5, saved.top + 38)) - ground).abs(),
        greaterThan(30),
        reason: 'the chosen colour',
      );
    });
  }

  for (final (name, colour, page) in [
    ('blue in the dark', const Color(0xFF0088FF), black),
    ('yellow in the light', const Color(0xFFFFCC00), white),
  ]) {
    testWidgets('a colour that stands out has none: $name', (t) async {
      final seen = await show(t, page, well(colour));
      final middle = t.getCenter(find.byType(GlassColorWell));
      expect(seen.colour(middle + const Offset(0, 7)), seen.colour(middle));
    });
  }
}
