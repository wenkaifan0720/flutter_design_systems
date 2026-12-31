import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => Fluent2App(home: home),
  controls: {
    'radios': () => Fluent2RadioGroup<String>(
      label: const Text('Delivery method'),
      value: 'Pickup',
      options: const [
        Fluent2Radio('Pickup', Text('Pickup')),
        Fluent2Radio('Courier', Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    'segments': () => Fluent2SegmentedButton<String>(
      segments: const [
        Fluent2ButtonSegment('Week', 'Week'),
        Fluent2ButtonSegment('Month', 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
