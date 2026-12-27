# Segmented control in Northern Lights

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/northern_lights.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/northern_lights.md) for options that can be on together.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Choose a reporting period

The chosen segment lights up, and the light moves along when you choose another.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSegmentedButton<String>(
          segments: const [
            AuroraSegment(value: 'Week', label: 'Week'),
            AuroraSegment(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the control.
- `expanded`: Whether the segments share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.
- `segments`: The choices. Each `AuroraSegment` has a value and a label.

API: [AuroraSegmentedButton](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
