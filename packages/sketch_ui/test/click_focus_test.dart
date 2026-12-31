import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => SketchApp(home: home),
  controls: {
    'radios': () => SketchRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => SketchSegmentedButton<String>(
      segments: const [
        SketchSegment(value: 'Week', label: 'Week'),
        SketchSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      selected: {'Week'},
      onSelectionChanged: (_) {},
    ),
  },
);
