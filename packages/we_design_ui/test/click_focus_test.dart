import 'package:ui_core_test/click_focus.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() => testClickHidesFocus(
  app: (home) => WeApp(home: home),
  controls: {
    'radios': () => WeRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => WeSegmentedButton<String>(
      segments: const [
        WeSegment(value: 'Week', label: 'Week'),
        WeSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
