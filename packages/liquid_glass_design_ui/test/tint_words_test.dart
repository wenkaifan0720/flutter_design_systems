import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The words on a button and on a chip of an opaque colour.
void main() {
  SceneBinding.instance;
  const size = Size(300, 120),
      white = Color(0xFFFFFFFF),
      black = Color(0xFF000000);
  // The system's twelve, light and dark (Human Interface Guidelines, Color).
  const colours = {
    'red': (Color(0xFFFF383C), Color(0xFFFF4245)),
    'orange': (Color(0xFFFF8D28), Color(0xFFFF9230)),
    'yellow': (Color(0xFFFFCC00), Color(0xFFFFD600)),
    'green': (Color(0xFF34C759), Color(0xFF30D158)),
    'mint': (Color(0xFF00C8B3), Color(0xFF00DAC3)),
    'teal': (Color(0xFF00C3D0), Color(0xFF00D2E0)),
    'cyan': (Color(0xFF00C0E8), Color(0xFF3CD3FE)),
    'blue': (Color(0xFF0088FF), Color(0xFF0091FF)),
    'indigo': (Color(0xFF6155F5), Color(0xFF6D7CFF)),
    'purple': (Color(0xFFCB30E0), Color(0xFFDB34F2)),
    'pink': (Color(0xFFFF2D55), Color(0xFFFF375F)),
    'brown': (Color(0xFFAC7F5E), Color(0xFFB78A66)),
  };

  double contrast(List<int> a, List<int> b) {
    double lum(List<int> c) =>
        Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
    final x = lum(a), y = lum(b);
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  Widget part(String form, Color tint, {Color? color}) => switch (form) {
    'button' => GlassButton(
      onPressed: () {},
      tint: tint,
      color: color,
      child: const Text('Save'),
    ),
    'group' => GlassButtonGroup(
      items: [GlassBarItem(label: const Text('Save'), onPressed: () {})],
      tint: tint,
    ),
    _ => GlassChip(
      label: const Text('Save'),
      selected: true,
      onSelected: (_) {},
      tint: tint,
      color: color,
    ),
  };

  RenderParagraph words(WidgetTester t) =>
      t.renderObject<RenderParagraph>(find.text('Save').last);

  // The contrast of the words with the glass just before them: the test's font fills the square of a letter.
  Future<double> read(WidgetTester t) async {
    final seen = await see(t), line = t.getRect(find.text('Save').last);
    return contrast(
      seen.colour(
        Offset(line.left + words(t).text.style!.fontSize! / 2, line.center.dy),
      ),
      seen.colour(Offset(line.left - 3, line.center.dy)),
    );
  }

  for (final form in ['button', 'chip', 'group']) {
    for (final dark in [false, true]) {
      final how = dark ? 'dark' : 'light';
      Future<void> show(
        WidgetTester t,
        Color tint, {
        Color? color,
        bool more = false,
      }) async {
        await t.pumpWidget(
          stage(
            part(form, tint, color: color),
            color: dark ? black : white,
            brightness: dark ? Brightness.dark : Brightness.light,
            contrast: more,
            size: size,
          ),
        );
        await t.pumpAndSettle();
      }

      testWidgets(
        'with more contrast the words of a $form read at 4.5:1, $how',
        (t) async {
          await ready(t, size: size);
          for (final MapEntry(key: name, value: (day, night))
              in colours.entries) {
            await show(t, dark ? night : day, more: true);
            if (form != 'group') {
              expect(words(t).text.style!.color, white, reason: name);
            }
            expect(await read(t), greaterThanOrEqualTo(4.5), reason: name);
          }
        },
      );

      // A bar's are black on a light colour, and take no colour of their own.
      if (form == 'group') continue;

      testWidgets('without it a $form keeps its colour and white words, $how', (
        t,
      ) async {
        for (final MapEntry(key: name, value: (day, night))
            in colours.entries) {
          final tint = dark ? night : day;
          await show(t, tint);
          expect(words(t).text.style!.color, white, reason: name);
          expect(t.widget<Glass>(find.byType(Glass)).tint, tint, reason: name);
        }
      });

      testWidgets('a $form wears the colour its words are given, $how', (
        t,
      ) async {
        await ready(t, size: size);
        final (day, night) = colours['yellow']!;
        final yellow = dark ? night : day;
        for (final more in [false, true]) {
          await show(t, yellow, color: black, more: more);
          expect(words(t).text.style!.color, black);
          // Black reads on it as it is, so the yellow stays.
          expect(t.widget<Glass>(find.byType(Glass)).tint, yellow);
          expect(await read(t), greaterThanOrEqualTo(4.5));
        }
      });
    }
  }

  testWidgets('a floating button hands its icon the colour it is given', (
    t,
  ) async {
    late Color? seen;
    await t.pumpWidget(
      stage(
        GlassFab(
          semanticLabel: 'New',
          tint: colours['yellow']!.$1,
          color: black,
          actions: [
            GlassFabAction(
              icon: const SizedBox(),
              label: 'Note',
              onPressed: () {},
            ),
          ],
          icon: Builder(
            builder: (context) {
              seen = IconTheme.of(context).color;
              return const SizedBox.square(dimension: 20);
            },
          ),
        ),
        size: size,
      ),
    );
    expect(seen, black);
  });

  testWidgets(
    'off, a button is as grey with a colour for its words as without',
    (t) async {
      Future<Color?> ink(Color? color) async {
        await t.pumpWidget(
          stage(
            GlassButton(
              onPressed: null,
              tint: colours['yellow']!.$1,
              color: color,
              child: const Text('Save'),
            ),
          ),
        );
        await t.pumpAndSettle();
        return words(t).text.style!.color;
      }

      expect(await ink(black), await ink(null));
    },
  );
}
