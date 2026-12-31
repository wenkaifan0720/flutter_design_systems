# Segmented control: `PixelSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`PixelTabBar`](tabs.md) for sections with content of their own.
- [`PixelRadioGroup`](radio-group.md) for an answer in a form.
- [`PixelToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`PixelSegmentedButton<T>(…)`

- `required List<PixelToggleOption<T>> options`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `bool expanded = false`: Whether it fills the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelToggleOption<T>(…)`: An option of a `PixelToggleGroup` or a `PixelSegmentedButton`.

- `required T value`: The value.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md).

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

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
```
