import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawMeterZone;

import '../grid/canvas.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a message or a tag is about.
///
/// {@category Status}
enum Win95Tone {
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

/// The colour of [tone], for a small area with a dark line round it.
Color win95ToneColor(Win95Colors c, Win95Tone tone) => switch (tone) {
  Win95Tone.neutral => c.isDark ? const Color(0xFF9A9A9E) : c.shadow,
  Win95Tone.info =>
    c.isDark ? const Color(0xFF5A96E0) : const Color(0xFF0000FF),
  Win95Tone.positive =>
    c.isDark ? const Color(0xFF5FD35F) : const Color(0xFF00A000),
  Win95Tone.caution => const Color(0xFFFFFF00),
  Win95Tone.critical =>
    c.isDark ? const Color(0xFFFF5A4D) : const Color(0xFFFF0000),
};

/// The background and the letters of a line in the colours of [tone]: those that
/// Windows kept for itself on a screen of 256 colours.
(Color, Color) win95ToneColors(Win95Colors c, Win95Tone tone) => switch (tone) {
  _ when c.isDark => (
    Color.lerp(c.field, win95ToneColor(c, tone), .28)!,
    Color.lerp(c.fieldText, win95ToneColor(c, tone), .5)!,
  ),
  Win95Tone.neutral => (c.face, c.secondaryText),
  Win95Tone.info => (const Color(0xFFA6CAF0), const Color(0xFF000080)),
  Win95Tone.positive => (const Color(0xFFC0DCC0), const Color(0xFF004000)),
  Win95Tone.caution => (const Color(0xFFFFFBC0), const Color(0xFF5A4000)),
  Win95Tone.critical => (const Color(0xFFFFC8C0), const Color(0xFF800000)),
};

/// The colour of a value that is as good as [zone] says, in a meter or a gauge.
Color win95ZoneColor(Win95Colors c, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum => c.progress,
  RawMeterZone.suboptimal =>
    c.isDark ? const Color(0xFFB0A030) : const Color(0xFF808000),
  RawMeterZone.critical =>
    c.isDark ? const Color(0xFFD05050) : const Color(0xFFC00000),
};

/// The sign of a [Win95Tone], 16 pixels wide and high.
///
/// {@category Icons}
class Win95ToneSign extends StatelessWidget {
  /// Draws the sign of [tone].
  const Win95ToneSign(this.tone, {super.key});

  /// What the sign says.
  final Win95Tone tone;

  @override
  Widget build(BuildContext context) {
    final color = win95ToneColor(Win95Theme.of(context).colors, tone);
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    return Win95Paint(
      size: (16, 16),
      painter: (canvas) {
        switch (tone) {
          case Win95Tone.neutral || Win95Tone.info:
            // A speech bubble, with a letter in it.
            win95Disc(canvas, 1, 0, 14, black);
            canvas
              ..rect(7, 13, 4, 2, black)
              ..rect(9, 15, 2, 1, black);
            win95Disc(canvas, 2, 1, 12, white);
            canvas
              ..rect(8, 12, 2, 2, white)
              ..rect(7, 3, 2, 2, color)
              ..rect(6, 6, 3, 1, color)
              ..rect(7, 7, 2, 4, color)
              ..rect(6, 11, 4, 1, color);
          case Win95Tone.positive:
            win95Disc(canvas, 1, 1, 14, black);
            win95Disc(canvas, 2, 2, 12, const Color(0xFF008000));
            canvas.bitmap(win95Tick, 5, 4, white);
          case Win95Tone.caution:
            for (var row = 0; row < 14; row++) {
              final half = row ~/ 2 + 1;
              canvas.rect(8 - half, row + 1, 2 * half, 1, black);
              if (row > 1 && row < 13) {
                canvas.rect(9 - half, row + 1, 2 * half - 2, 1, color);
              }
            }
            canvas
              ..rect(7, 6, 2, 4, black)
              ..rect(7, 11, 2, 2, black);
          case Win95Tone.critical:
            win95Disc(canvas, 1, 1, 14, black);
            win95Disc(canvas, 2, 2, 12, const Color(0xFFE00000));
            canvas.bitmap(_cross, 5, 5, white);
        }
      },
    );
  }
}

final Win95Bitmap _cross = Win95Bitmap(const [
  '##..##',
  '######',
  '.####.',
  '.####.',
  '######',
  '##..##',
]);
