import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => HologramApp(home: home),
  controls: {
    'radios': () => HologramRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const [
        HologramRadioOption(value: 'Pickup', label: 'Pickup'),
        HologramRadioOption(value: 'Courier', label: 'Courier'),
      ],
      groupValue: 'Pickup',
      onChanged: (_) {},
    ),
    'segments': () => HologramSegmentedButton<String>(
      options: const [
        HologramToggleOption(value: 'Week', label: 'Week'),
        HologramToggleOption(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
