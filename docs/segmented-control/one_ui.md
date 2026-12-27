# Segmented control in One UI

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/one_ui.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/one_ui.md) for options that can be on together.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a reporting period

A grey pill lies under the chosen segment. It glides along when you choose another, and a finger can carry it.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneSegmentedButton<String>(
          segments: const [
            OneSegment(value: 'Week', label: 'Week'),
            OneSegment(value: 'Month', label: 'Month'),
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
  const OneApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the control.
- `expanded`: Whether the segments share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.
- `segments`: The choices. Each `OneSegment` has a value and a label.

API: [OneSegmentedButton](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
