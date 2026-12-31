# Segmented control: `CivicSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`CivicTabBar`](tabs.md) for sections with content of their own.
- [`CivicRadioGroup`](radio-group.md) for an answer in a form.
- [`CivicToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`CivicSegmentedControl<T>(…)`

- `required List<CivicSegment<T>> segments`: The options, in order.
- `required T? value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.

## Its pieces

`CivicSegment<T>(…)`: An option of a `CivicToggleGroup` or a `CivicSegmentedControl`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.
- `String? semanticLabel`: The name for a screen reader; `label` when null.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSegmentedControl<String>(
        labelText: 'Report period',
        segments: const [
          CivicSegment(value: 'Week', label: 'Week'),
          CivicSegment(value: 'Month', label: 'Month'),
        ],
        value: period,
        onChanged: (next) => setState(() => period = next),
      ),
      Text('Report period: $period'),
    ],
  );
}
```
