import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => CivicApp(home: home),
  controls: {
    'radios': () => CivicRadioGroup<String>(
      labelText: 'Delivery method',
      groupValue: 'Pickup',
      children: const [
        CivicRadio(value: 'Pickup', labelText: 'Pickup'),
        CivicRadio(value: 'Courier', labelText: 'Courier'),
      ],
      onChanged: (_) {},
    ),
    'segments': () => CivicSegmentedControl<String>(
      labelText: 'Report period',
      segments: const [
        CivicSegment(value: 'Week', label: 'Week'),
        CivicSegment(value: 'Month', label: 'Month'),
      ],
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
