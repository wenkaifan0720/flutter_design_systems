# Segmented control in Pixel

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/pixel_art.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/pixel_art.md) for options that can be on together.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a reporting period

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelSegmentedButton<String>(
          options: const [
            PixelToggleOption(value: 'Week', label: 'Week'),
            PixelToggleOption(value: 'Month', label: 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const PixelGapY(6),
        Text('Report period: $period'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `options`: The segments.
- `value`: The one chosen.
- `semanticLabel`: The row's name, for a screen reader.
- `onChanged`: Called with the new choice; null turns the row off.

API: [PixelSegmentedButton](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
