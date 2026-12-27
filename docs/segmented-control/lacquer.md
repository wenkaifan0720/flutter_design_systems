# Segmented control in Art Deco

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/lacquer.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/lacquer.md) for options that can be on together.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a reporting period

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSegmentedButton<String>(
          segments: const [
            LacquerSegment(value: 'Week', label: Text('Week')),
            LacquerSegment(value: 'Month', label: Text('Month')),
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
  const LacquerApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The choices.
- `value`: The current value.
- `onChanged`: Called with a new choice; null turns it off.
- `semanticLabel`: The group's name, for a screen reader.
- `expand`: Whether the segments share the whole width.

API: [LacquerSegmentedButton](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
