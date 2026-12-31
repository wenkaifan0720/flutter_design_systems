import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => StreamlineApp(home: home),
  controls: {
    'radios': () => StreamlineRadioGroup<String>(
      legendText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => StreamlineSegmentedButton<String>(
      options: const [
        StreamlineToggleOption(value: 'Week', label: 'Week'),
        StreamlineToggleOption(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
