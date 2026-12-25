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

- `segments`: The segments, in order.
- `selected`: The chosen values.
- `onSelectionChanged`: Called with the new choice; null turns the row off.
- `multiSelectionEnabled`: Whether several can be chosen.
- `emptySelectionAllowed`: Whether none may be.
- `expand`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `semanticLabel`: What a screen reader calls the row.
- `style`: Overrides, over `SketchThemeData.segmentedStyle`, for the chosen segment's box and every segment's text; `RawStyle.corners` gives the row's box and each segment's corners their steps (one per corner).

API: [SketchSegmentedButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
