import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => PixelApp(home: home),
  controls: {
    'radios': () => PixelRadioGroup<String>(
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => PixelSegmentedButton<String>(
      options: const [
        PixelToggleOption(value: 'Week', label: 'Week'),
        PixelToggleOption(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
