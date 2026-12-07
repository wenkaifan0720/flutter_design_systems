// NeumorphicThemeData.from in ui_core's palette maths: the wall keeps the ground's hue in a soft material's band (no
// darker than tone 85 by day, no lighter than tone 20 by night); the pigment is the fill as given, its words white or
// the wall's near-black, whichever reads better on it, and its accent words its own hue at the look's tone.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

// How far apart two colours' hues stand round the wheel, in degrees.
double _hueGap(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  for (final (ground, brightness) in const [
    (Color(0xff1f3a68), Brightness.light),
    (Color(0xff101010), Brightness.light),
    (Color(0xffe5dfcf), Brightness.dark),
    (Color(0xffffffff), Brightness.dark),
  ]) {
    test(
      "the wall keeps $ground's hue in the material's band by ${brightness.name}",
      () {
        final c = NeumorphicThemeData.from(
          background: ground,
          pigment: const Color(0xff7542a3),
          brightness: brightness,
        ).colors;
        final tone = RawHct.fromColor(c.background).tone;
        if (brightness == Brightness.light) {
          expect(tone, inInclusiveRange(84.5, 93.5));
        } else {
          expect(tone, inInclusiveRange(9.5, 20.5));
        }
        if (RawHct.fromColor(ground).chroma > 8) {
          expect(_hueGap(c.background, ground), lessThan(12));
        }
      },
    );
  }

  for (final pigment in const [
    Color(0xff1f3a68),
    Color(0xff2e7d32),
    Color(0xff7542a3),
    Color(0xffc9a227),
    Color(0xfff4b6c2),
  ]) {
    for (final brightness in Brightness.values) {
      test(
        "the pigment $pigment is the fill as given, its words the look's, by ${brightness.name}",
        () {
          final c = NeumorphicThemeData.from(
            background: const Color(0xffe4e8ee),
            pigment: pigment,
            brightness: brightness,
          ).colors;
          expect(c.accent, pigment);
          expect(_hueGap(c.accentText, pigment), lessThan(12));
          expect(
            RawHct.fromColor(c.accentText).tone,
            closeTo(brightness == Brightness.light ? 40 : 80, 1),
          );
          expect(
            c.onAccent == const Color(0xffffffff) ||
                RawHct.fromColor(c.onAccent).tone < 10,
            isTrue,
            reason: '${c.onAccent}',
          );
        },
      );
    }
  }

  test("a pigment's words: white on a deep fill, the wall's near-black on a pale one", () {
    Color on(Color pigment) => NeumorphicThemeData.from(
      background: const Color(0xffe4e8ee),
      pigment: pigment,
    ).colors.onAccent;
    expect(on(const Color(0xff1f3a68)), const Color(0xffffffff));
    expect(RawHct.fromColor(on(const Color(0xfff4b6c2))).tone, lessThan(10));
  });
}
