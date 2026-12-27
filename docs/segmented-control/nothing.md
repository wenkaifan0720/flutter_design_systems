# Segmented control in Nothing OS

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/nothing.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/nothing.md) for options that can be on together.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Choose a reporting period

The chosen segment is black, or white on a dark page, and glides to the next one you choose.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSegmentedButton<String>(
          segments: const [
            NothingSegment(value: 'Week', label: 'Week'),
            NothingSegment(value: 'Month', label: 'Month'),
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
  const NothingApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the control.
- `expanded`: Whether the segments share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.
- `segments`: The choices. Each `NothingSegment` has a value and a label.

API: [NothingSegmentedButton](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
