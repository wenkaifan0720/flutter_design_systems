# Segmented control in Material (Flutter)

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/material.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/material.md) for options that can be on together.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Choose a reporting period

```dart
import 'package:material_ui/material_ui.dart';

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
    children: [
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'Week', label: Text('Week')),
          ButtonSegment(value: 'Month', label: Text('Month')),
        ],
        selected: {period},
        onSelectionChanged: (next) => setState(() => period = next.single),
      ),
      const SizedBox(height: 12),
      Text('Report period: $period'),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ChoosePeriod())),
  ),
);
```

## Parameters

- `segments`: The choices, as ButtonSegment values with labels or icons.
- `selected`: The chosen values.
- `onSelectionChanged`: Called with the next set of chosen values.
- `multiSelectionEnabled`: Whether more than one segment can be chosen.
- `emptySelectionAllowed`: Whether every segment can be cleared.
- `showSelectedIcon`: Whether a chosen segment shows a check mark.

API: [SegmentedButton](https://pub.dev/documentation/material_ui/latest/material_ui/SegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
