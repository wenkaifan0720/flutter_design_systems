import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => RetroDesktopApp(home: home),
  controls: {
    'radios': () => RetroDesktopRadioGroup<String>(
      labelText: 'Delivery method',
      value: 'Pickup',
      options: const [
        RetroDesktopRadio('Pickup', 'Pickup'),
        RetroDesktopRadio('Courier', 'Courier'),
      ],
      onChanged: (_) {},
    ),
    'segments': () => RetroDesktopSegmentedButton<String>(
      segments: const [
        RetroDesktopButtonSegment('Week', 'Week'),
        RetroDesktopButtonSegment('Month', 'Month'),
      ],
      label: const Text('Reporting period'),
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
