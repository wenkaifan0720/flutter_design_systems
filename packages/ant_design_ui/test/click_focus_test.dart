import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => AntApp(home: home),
  controls: {
    'radios': () => AntRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => AntSegmented<String>(
      segments: const [
        AntSegment(value: 'Week', label: 'Week'),
        AntSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
