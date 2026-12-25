# Segmented control in Civic

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/civic.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/civic.md) for options that can be on together.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a reporting period

Tab reaches the chosen answer; the arrow keys move to the next and choose it.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSegmentedControl<String>(
        labelText: 'Report period',
        segments: const [
          CivicSegment(value: 'Week', label: 'Week'),
          CivicSegment(value: 'Month', label: 'Month'),
        ],
        value: period,
        onChanged: (next) => setState(() => period = next),
      ),
      Text('Report period: $period'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The answers, each with its value and label.
- `value`: The answer chosen.
- `onChanged`: Receives the answer chosen.
- `labelText`: Asks the question.
- `helperText`: Says more under the question.

API: [CivicSegmentedControl](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
