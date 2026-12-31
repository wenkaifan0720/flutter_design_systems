import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => ApplianceApp(home: home),
  controls: {
    'radios': () => ApplianceRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      value: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => ApplianceSegmentedButton<String>(
      segments: const [
        ApplianceSegment(value: 'Week', label: Text('Week')),
        ApplianceSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
