import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => AuroraApp(home: home),
  controls: {
    'radios': () => AuroraRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => AuroraSegmentedButton<String>(
      segments: const [
        AuroraSegment(value: 'Week', label: 'Week'),
        AuroraSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
