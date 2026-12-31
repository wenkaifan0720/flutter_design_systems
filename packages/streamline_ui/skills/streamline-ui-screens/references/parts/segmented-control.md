# Segmented control: `StreamlineSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`StreamlineTabBar`](tabs.md) for sections with content of their own.
- [`StreamlineRadioGroup`](radio-group.md) for an answer in a form.
- [`StreamlineToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`StreamlineSegmentedButton<T>(…)`

- `required List<StreamlineToggleOption<T>> options`: The options, in order.
- `required T? value`: The chosen value; null when none is.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables the control.
- `bool expanded = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineToggleOption<T>(…)`: One option of a `StreamlineSegmentedButton` or a `StreamlineToggleGroup`.

- `required T value`: The value.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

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
```
