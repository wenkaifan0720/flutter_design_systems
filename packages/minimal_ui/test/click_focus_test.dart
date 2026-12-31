import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => MinimalApp(home: home),
  controls: {
    'radios': () => MinimalRadioGroup<String>(
      semanticLabel: 'Delivery method',
      value: 'Pickup',
      options: const [
        MinimalRadioOption(value: 'Pickup', label: Text('Pickup')),
        MinimalRadioOption(value: 'Courier', label: Text('Courier')),
      ],
      onChanged: (_) {},
    ),
    'segments': () => MinimalSegmentedButton<String>(
      segments: const [
        MinimalButtonSegment('Week', Text('Week')),
        MinimalButtonSegment('Month', Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
