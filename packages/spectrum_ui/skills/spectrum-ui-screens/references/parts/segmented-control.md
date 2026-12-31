# Segmented control: `SpectrumSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`SpectrumTabs`](tabs.md) for sections with content of their own.
- [`SpectrumRadioGroup`](radio-group.md) for an answer in a form.
- [`SpectrumToggleButtonGroup`](toggle-group.md) for options that can be on together.

## How it is made

`SpectrumSegmentedControl<T>(…)`

- `required List<SpectrumSegment<T>> segments`: The options, in order.
- `required T? value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `bool expand = false`: Whether the options share the whole width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumSegment<T>(…)`: An option of a `SpectrumSegmentedControl`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool showLabel = true`: Whether the label is shown beside the `icon`.
- `bool enabled = true`: Whether it can be selected.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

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
```
