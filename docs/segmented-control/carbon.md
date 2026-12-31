# Segmented control in IBM Carbon

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/carbon.md) for options that can be on together.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a reporting period

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSegmentedButton<String>(
          segments: const [
            CarbonSegment(value: 'Week', label: 'Week'),
            CarbonSegment(value: 'Month', label: 'Month'),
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
  const CarbonApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The segments, at least two.
- `selected`: The values of the selected segments.
- `onSelectionChanged`: Called with the values selected after a press; null disables it.
- `multiSelectionEnabled`: Whether more than one can be selected.
- `emptySelectionAllowed`: Whether the last one can be deselected.
- `expand`: Whether it fills the width; otherwise it is as wide as its labels.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `CarbonThemeData.segmentedStyle`.

API: [CarbonSegmentedButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its words and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
