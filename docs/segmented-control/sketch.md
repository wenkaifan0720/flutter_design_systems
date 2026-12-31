# Segmented control in Sketch

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/sketch.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/sketch.md) for options that can be on together.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a reporting period

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchSegmentedButton<String>(
          segments: const [
            SketchSegment(value: 'Week', label: 'Week'),
            SketchSegment(value: 'Month', label: 'Month'),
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
  const SketchApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The options, in order.
- `selected`: The values of the chosen options.
- `onSelectionChanged`: Called with the chosen values after a press; null disables it.
- `multiSelectionEnabled`: Whether several options can be chosen.
- `emptySelectionAllowed`: Whether the last chosen option can be deselected.
- `expand`: Whether it fills the available width.
- `semanticLabel`: The name for a screen reader.
- `style`: The style; it overrides `SketchThemeData.segmentedStyle`.

API: [SketchSegmentedButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
