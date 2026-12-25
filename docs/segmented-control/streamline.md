# Segmented control in Streamline

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/streamline.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/streamline.md) for options that can be on together.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a reporting period

Piano keys in one bank: the chosen key latches down and the one before it springs back.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSegmentedButton<String>(
          options: const [
            StreamlineToggleOption(value: 'Week', label: 'Week'),
            StreamlineToggleOption(value: 'Month', label: 'Month'),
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
  const StreamlineApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `options`: The choices: each a `StreamlineToggleOption` with a value and a label.
- `value`: The chosen value.
- `onChanged`: Receives the chosen value; null turns it off.
- `expanded`: Whether the segments share the whole width.
- `semanticLabel`: Names the group for a screen reader.

API: [StreamlineSegmentedButton](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
