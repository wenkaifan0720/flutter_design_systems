# Segmented control: `PolariscopeSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`PolariscopeTabBar`](tabs.md) for sections with content of their own.
- [`PolariscopeRadioGroup`](radio-group.md) for an answer in a form.
- [`PolariscopeToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`PolariscopeSegmentedButton<T>(…)`

- `required List<PolariscopeToggleOption<T>> options`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `bool expanded = false`: Whether it fills the width, with all options equally wide.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeToggleOption<T>(…)`: An option of a `PolariscopeSegmentedButton`.

- `required T value`: The value that choosing it gives.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSegmentedButton<String>(
          options: const [
            PolariscopeToggleOption(value: 'Week', label: 'Week'),
            PolariscopeToggleOption(value: 'Month', label: 'Month'),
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
