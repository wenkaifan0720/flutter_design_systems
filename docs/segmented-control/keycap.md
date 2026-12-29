# Segmented control in Keycap

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/keycap.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/keycap.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/keycap.md) for options that can be on together.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Choose a reporting period

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KeycapSegmentedButton<String>(
          segments: const [
            KeycapSegment(value: 'Week', label: Text('Week')),
            KeycapSegment(value: 'Month', label: Text('Month')),
          ],
          semanticLabel: 'Reporting period',
          selected: {period},
          onSelectionChanged: (next) => setState(() => period = next.first),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The keys.
- `selected`: What is chosen.
- `semanticLabel`: The row's name, for a screen reader.
- `onSelectionChanged`: Called with the new choice; null turns the row off.
- `tray`: Whether the choices lie in one tray, the chosen one a key and the others plain words; the theme's tabTray when null.

API: [KeycapSegmentedButton](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
