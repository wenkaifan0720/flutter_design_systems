import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'scene.dart';

// A colour well and a picker's swatches can be told from the page they stand on, whatever their colour.
void main() {
  Finder byCode(String code) =>
      find.byWidgetPredicate((w) => w is RawButton && w.semanticValue == code);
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
          saved = t.getRect(byCode(page == black ? '#000000' : '#FFFFFF').last);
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

  testWidgets('the keyboard on a colour of the grid has a ring of its own', (
    t,
  ) async {
    final seen = await show(
      t,
      white,
      SizedBox(
        width: 386,
        child: GlassColorPicker(
          value: const Color(0xFFFF4015),
          onChanged: (_) {},
        ),
      ),
    );
    List<int> at(Seen seen, String colour) => seen.colour(
      t.getRect(byCode(colour).first).topCenter + const Offset(0, 1),
    );
    expect(at(seen, '#FF4015'), [255, 255, 255], reason: 'the chosen one');
    for (var i = 0; i < 12; i++) {
      if (FocusManager.instance.primaryFocus!.debugLabel == 'colour') break;
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(at(await see(t), '#FF4015'), [0, 136, 255]);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    final moved = await see(t);
    expect(at(moved, '#FF4015'), [255, 255, 255]);
    expect(at(moved, '#FF6A00'), [0, 136, 255]);
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'the tracks of the opacity and of a channel run the way their knobs do, ${way.name}',
      (t) async {
        for (final mode in [
          GlassColorPickerMode.grid,
          GlassColorPickerMode.sliders,
        ]) {
          final seen = await show(
            t,
            white,
            Directionality(
              textDirection: way,
              child: SizedBox(
                width: 424,
                child: GlassColorPicker(
                  value: const Color(0x80800000),
                  onChanged: (_) {},
                  mode: mode,
                ),
              ),
            ),
          );
          // The opacity's lies under the grid; the red's is the first of the sliders.
          final track = t.getRect(
            find
                .byWidgetPredicate(
                  (w) => w.runtimeType.toString() == '_ColourSlider',
                )
                .first,
          );
          List<int> at(double share) => seen.colour(
            Offset(
              way == TextDirection.ltr
                  ? track.left + track.width * share
                  : track.right - track.width * share,
              track.center.dy,
            ),
          );
          final [red, green, _] = at(.95);
          if (mode == GlassColorPickerMode.grid) {
            expect(red, moreOrLessEquals(128, epsilon: 12));
            expect(green, lessThan(20));
            expect(at(.05)[1], greaterThan(150), reason: 'clear');
          } else {
            expect(red, greaterThan(230));
            expect(at(.05)[0], lessThan(25));
          }
        }
      },
    );
  }
}
