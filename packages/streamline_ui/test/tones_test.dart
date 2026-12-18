// Streamline's status tones stay apart in each palette, by day and by night,
// so a reader tells a success from a warning by its colour as well as by its
// mark (ui_core_test's DesignToneCheck).
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/status.dart' show toneColors;
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  test('the status glasses stay apart', () {
    DesignToneSet set(Brightness brightness, StreamlineColors c) =>
        DesignToneSet(
          palette: 'Streamline',
          brightness: brightness,
          tones: {
            for (final tone in StreamlineTone.values)
              if (tone != StreamlineTone.neutral)
                tone.name: toneColors(c, tone).glass,
          },
        );
    const DesignToneCheck(label: 'Streamline').check([
      set(Brightness.light, const StreamlineColors.day()),
      set(Brightness.dark, const StreamlineColors.night()),
    ]).verify();
  });
}
