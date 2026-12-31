import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => HyperApp(home: home),
  controls: {
    'radios': () => HyperRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => HyperSegmentedButton<String>(
      segments: const [
        HyperSegment(value: 'Week', label: 'Week'),
        HyperSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
