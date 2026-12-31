import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => CyberdeckApp(home: home),
  controls: {
    'radios': () => CyberdeckRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => CyberdeckSegmentedButton<String>(
      segments: const [
        CyberdeckSegment(value: 'Week', label: Text('Week')),
        CyberdeckSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
