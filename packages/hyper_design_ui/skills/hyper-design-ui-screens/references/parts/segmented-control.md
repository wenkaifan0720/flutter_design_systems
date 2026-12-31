# Segmented control: `HyperSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`HyperTabBar`](tabs.md) for sections with content of their own.
- [`HyperRadioGroup`](radio-group.md) for an answer in a form.
- [`HyperToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`HyperSegmentedButton<T>(…)`

- `required List<HyperSegment<T>> segments`: The segments in their order.
- `required T? value`: The chosen value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `bool expand = false`: Whether it fills the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperSegment<T>(…)`: A segment of a `HyperSegmentedButton` or an option of a `HyperToggleGroup`.

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperSegmentedButton<String>(
          segments: const [
            HyperSegment(value: 'Week', label: 'Week'),
            HyperSegment(value: 'Month', label: 'Month'),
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
