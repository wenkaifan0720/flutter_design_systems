import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => StudioApp(home: home),
  controls: {
    'radios': () => StudioRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      value: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => StudioSegmentedButton<String>(
      segments: const [
        StudioSegment(value: 'Week', label: Text('Week')),
        StudioSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
