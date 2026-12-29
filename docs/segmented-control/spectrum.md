# Segmented control in Adobe Spectrum

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/spectrum.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/spectrum.md) for options that can be on together.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose a reporting period

The marker moves to the segment you choose.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSegmentedControl<String>(
          segments: const [
            SpectrumSegment(value: 'Week', label: 'Week'),
            SpectrumSegment(value: 'Month', label: 'Month'),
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
  const SpectrumApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the control.
- `expand`: Whether the segments share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.
- `segments`: The choices. Each `SpectrumSegment` has a value and a label.

API: [SpectrumSegmentedControl](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its words and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
