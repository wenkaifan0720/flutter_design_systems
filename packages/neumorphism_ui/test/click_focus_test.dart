import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => NeumorphicApp(home: home),
  controls: {
    'radios': () => NeumorphicRadioGroup<String>(
      semanticLabel: 'Delivery method',
      value: 'Pickup',
      options: const [
        NeumorphicRadio('Pickup', label: Text('Pickup')),
        NeumorphicRadio('Courier', label: Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    'segments': () => NeumorphicSegmentedButton<String>(
      segments: const [
        NeumorphicButtonSegment('Week', label: Text('Week')),
        NeumorphicButtonSegment('Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
