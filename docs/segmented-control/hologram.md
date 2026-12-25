# Segmented control in Hologram

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/hologram.md) for options that can be on together.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a reporting period

The control is one tab stop: the arrow keys move the choice. Options too wide for the row share it and wrap their words.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSegmentedButton<String>(
          options: const [
            HologramToggleOption(value: 'Week', label: 'Week'),
            HologramToggleOption(value: 'Month', label: 'Month'),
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
  const HologramApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `options`: The options: `HologramToggleOption`s, each a value with its words and glyph.
- `value`: The option chosen.
- `onChanged`: Called with the option chosen; null turns the control off.
- `expanded`: Whether the options share the width they are given.
- `semanticLabel`: What a screen reader calls the control.
- `style`: Overrides, over `HologramThemeData.segmentedStyle`.

API: [HologramSegmentedButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
