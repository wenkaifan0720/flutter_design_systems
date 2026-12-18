// Hologram's status tones stay apart in each palette, by day and by night,
// so a reader tells a success from a warning by its colour as well as by its
// mark (ui_core_test's DesignToneCheck).
// Hologram's tones turn with its hue, so the check walks the hue round.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  test('the status tones stay apart at every hue', () {
    DesignToneSet set(String palette, Brightness b, HologramColors c) =>
        DesignToneSet(
          palette: palette,
          brightness: b,
          tones: {
            'info': c.info,
            'success': c.success,
            'warning': c.warning,
            'danger': c.danger,
          },
        );
    const DesignToneCheck(label: 'Hologram').check([
      for (var hue = 0.0; hue < 360; hue += 5) ...[
        set(
          'hue ${hue.round()}',
          Brightness.dark,
          HologramColors.night(hue: hue),
        ),
        for (final style in HologramDayStyle.values)
          set(
            'hue ${hue.round()}, ${style.name}',
            Brightness.light,
            HologramColors.day(hue: hue, style: style),
          ),
      ],
    ]).verify();
  });
}
