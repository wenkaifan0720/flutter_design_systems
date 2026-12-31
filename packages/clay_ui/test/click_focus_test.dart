import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => ClayApp(home: home),
  controls: {
    'radios': () => ClayRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => ClaySegmentedButton<String>(
      segments: const [
        ClaySegment(value: 'Week', label: Text('Week')),
        ClaySegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      selected: 'Week',
      onChanged: (_) {},
    ),
  },
);
