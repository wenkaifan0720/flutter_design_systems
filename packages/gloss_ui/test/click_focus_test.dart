import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => GlossApp(home: home),
  controls: {
    'radios': () => GlossRadioGroup<String>(
      semanticLabel: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => GlossSegmentedButton<String>(
      segments: const [
        GlossSegment(value: 'Week', label: Text('Week')),
        GlossSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      selected: 'Week',
      onChanged: (_) {},
    ),
  },
);
