import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => LacquerApp(home: home),
  controls: {
    'radios': () => LacquerRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => LacquerSegmentedButton<String>(
      segments: const [
        LacquerSegment(value: 'Week', label: Text('Week')),
        LacquerSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
