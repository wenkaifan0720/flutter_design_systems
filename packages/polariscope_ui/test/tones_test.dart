// Polariscope's status tones stay apart in each palette, by day and by night,
// so a reader tells a success from a warning by its colour as well as by its
// mark (ui_core_test's DesignToneCheck).
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  test('the status tones stay apart', () {
    DesignToneSet set(Brightness brightness, PolariscopeColors c) =>
        DesignToneSet(
          palette: 'Polariscope',
          brightness: brightness,
          tones: {
            'info': c.info,
            'success': c.success,
            'warning': c.warning,
            'danger': c.danger,
          },
        );
    const DesignToneCheck(label: 'Polariscope').check([
      set(Brightness.light, const PolariscopeColors.day()),
      set(Brightness.dark, const PolariscopeColors.night()),
    ]).verify();
  });
}
