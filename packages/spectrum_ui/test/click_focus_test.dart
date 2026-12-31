import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => SpectrumApp(home: home),
  controls: {
    'radios': () => SpectrumRadioGroup<String>(
      labelText: 'Delivery method',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    'segments': () => SpectrumSegmentedControl<String>(
      segments: const [
        SpectrumSegment(value: 'Week', label: 'Week'),
        SpectrumSegment(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
