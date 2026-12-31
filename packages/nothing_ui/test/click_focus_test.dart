import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => NothingApp(home: home),
  controls: {
    'radios': () => NothingRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => NothingSegmentedButton<String>(
      segments: const [
        NothingSegment(value: 'Week', label: 'Week'),
        NothingSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
