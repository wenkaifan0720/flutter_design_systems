import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a tag, a banner or a meter says with its colour.
///
/// {@category Status}
enum MacOs9Tone {
  /// Nothing in particular.
  neutral,

  /// Something to know.
  info,

  /// Something went well.
  positive,

  /// Something to look after.
  caution,

  /// Something went wrong.
  critical,
}

/// The pale ground and the strong colour of [tone].
(Color, Color) macOs9ToneColors(MacOs9Colors c, MacOs9Tone tone) =>
    switch ((tone, c.isDark)) {
      (MacOs9Tone.neutral, _) => (c.face, c.secondaryText),
      (MacOs9Tone.info, false) => (c.accent.light, c.accent.deep),
      (MacOs9Tone.info, true) => (
        Color.lerp(c.face, c.accent.base, .15)!,
        c.accent.light,
      ),
      (MacOs9Tone.positive, false) => (
        const Color(0xFFCCFFCC),
        const Color(0xFF006600),
      ),
      (MacOs9Tone.positive, true) => (
        const Color(0xFF234A2A),
        const Color(0xFF99DD99),
      ),
      (MacOs9Tone.caution, false) => (
        const Color(0xFFFFFFCC),
        const Color(0xFF885500),
      ),
      (MacOs9Tone.caution, true) => (
        const Color(0xFF4A4630),
        const Color(0xFFFFCC66),
      ),
      (MacOs9Tone.critical, false) => (const Color(0xFFFFCCCC), c.error),
      (MacOs9Tone.critical, true) => (const Color(0xFF5A2A2A), c.error),
    };

/// The sign of [tone], 16 pixels wide and high: a shape of its own for each, so
/// that nobody has to tell them by their colours.
class MacOs9ToneSign extends StatelessWidget {
  /// Draws the sign of [tone].
  const MacOs9ToneSign(this.tone, {super.key});

  /// What the sign says.
  final MacOs9Tone tone;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    return MacOs9Paint(
      size: (16, 16),
      painter: (canvas) {
        switch (tone) {
          case MacOs9Tone.neutral || MacOs9Tone.info:
            macOs9Disc(canvas, 1, 1, 14, black);
            macOs9Disc(
              canvas,
              2,
              2,
              12,
              tone == MacOs9Tone.info ? c.accent.dark : c.shades[6],
            );
            canvas
              ..rect(7, 4, 2, 2, white)
              ..rect(7, 7, 2, 5, white);
          case MacOs9Tone.positive:
            macOs9Disc(canvas, 1, 1, 14, black);
            macOs9Disc(canvas, 2, 2, 12, const Color(0xFF339933));
            canvas.picture(_tick, 4, 5, c, color: white);
          case MacOs9Tone.caution:
            for (var row = 0; row < 14; row++) {
              final half = row ~/ 2 + 1;
              canvas.rect(8 - half, row + 1, 2 * half, 1, black);
              if (row > 1 && row < 13) {
                canvas.rect(
                  9 - half,
                  row + 1,
                  2 * half - 2,
                  1,
                  const Color(0xFFFFCC00),
                );
              }
            }
            canvas
              ..rect(7, 6, 2, 4, black)
              ..rect(7, 11, 2, 2, black);
          case MacOs9Tone.critical:
            void plate(int inset, Color color) {
              for (var row = inset; row < 14 - inset; row++) {
                final cut = [
                  4 - row + inset,
                  row + inset - 9,
                  0,
                ].reduce((a, b) => a > b ? a : b);
                final from = inset + cut;
                canvas.rect(1 + from, 1 + row, 14 - 2 * from, 1, color);
              }
            }
            plate(0, black);
            plate(1, const Color(0xFFDD0000));
            canvas.rect(4, 7, 8, 2, white);
        }
      },
    );
  }
}

final MacOs9Picture _tick = MacOs9Picture(const [
  '......I',
  '.....II',
  'I...II.',
  'II.II..',
  '.III...',
  '..I....',
]);
