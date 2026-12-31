# Segmented control: `AntSegmented`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`AntTabs`](tabs.md) for sections with content of their own.
- [`AntRadioGroup`](radio-group.md) for an answer in a form.
- [`AntRadioGroup.buttons`](toggle-group.md) for options that can be on together.

## How it is made

`AntSegmented<T>(…)`

- `required List<AntSegment<T>> segments`: The options, in order.
- `required T value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `AntSize size = AntSize.middle`: The size on a desktop.
- `bool block = false`: Whether they share the whole width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntSegment<T>(…)`: An option of an `AntSegmented`, with a label, an icon or both.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool showLabel = true`: Whether the label is shown beside the `icon`.
- `bool enabled = true`: Whether it can be selected.

`AntSize`: `small`, `middle`, `large`

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSegmented<String>(
          segments: const [
            AntSegment(value: 'Week', label: 'Week'),
            AntSegment(value: 'Month', label: 'Month'),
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
