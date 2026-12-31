import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => FrostedApp(home: home),
  controls: {
    'radios': () => FrostedRadioGroup<String>(
      labelText: 'Delivery method',
      value: 'Pickup',
      options: const [
        FrostedRadio('Pickup', Text('Pickup')),
        FrostedRadio('Courier', Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    'segments': () => FrostedSegmentedButton<String>(
      segments: const [
        FrostedButtonSegment('Week', Text('Week')),
        FrostedButtonSegment('Month', Text('Month')),
      ],
      label: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
