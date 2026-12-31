import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => ExpressiveApp(home: home),
  controls: {
    'radios': () => ExpressiveRadioGroup<String>(
      semanticLabel: 'Delivery method',
      value: 'Pickup',
      options: const [
        ExpressiveRadioOption(value: 'Pickup', label: Text('Pickup')),
        ExpressiveRadioOption(value: 'Courier', label: Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    'segments': () => ExpressiveSegmentedButton<String>(
      segments: const [
        ExpressiveButtonSegment('Week', Text('Week')),
        ExpressiveButtonSegment('Month', Text('Month')),
      ],
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
