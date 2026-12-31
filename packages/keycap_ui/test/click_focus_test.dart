import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => KeycapApp(home: home),
  controls: {
    'radios': () => KeycapRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => KeycapSegmentedButton<String>(
      segments: const [
        KeycapSegment(value: 'Week', label: Text('Week')),
        KeycapSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      selected: {'Week'},
      onSelectionChanged: (_) {},
    ),
  },
);
