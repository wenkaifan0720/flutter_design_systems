# Segmented control: `BrutalSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`BrutalTabBar`](tabs.md) for sections with content of their own.
- [`BrutalRadio`](radio-group.md) for an answer in a form.
- [`BrutalToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`BrutalSegmentedButton<T>(…)`

- `required List<BrutalSegment<T>> segments`: The choices, in their order.
- `required T value`: The selected value.
- `required ValueChanged<T>? onChanged`: Called with the selected value; null disables the control.
- `bool? expand`: Whether it fills the width; null does so in a window below 600.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `segments.length >= 2`.

## Its pieces

`BrutalSegment<T>(…)`: A choice of a `BrutalSegmentedButton`.

- `required T value`: The value.
- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader when the label isn't enough, such as "Drive, 12 min" for "12 min"; null uses `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSegmentedButton<String>(
          segments: const [
            BrutalSegment(value: 'Week', label: Text('Week')),
            BrutalSegment(value: 'Month', label: Text('Month')),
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
