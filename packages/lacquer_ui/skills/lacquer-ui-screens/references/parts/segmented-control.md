# Segmented control: `LacquerSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`LacquerTabBar`](tabs.md) for sections with content of their own.
- [`LacquerRadioGroup`](radio-group.md) for an answer in a form.
- [`LacquerToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`LacquerSegmentedButton<T>(…)`

- `required List<LacquerSegment<T>> segments`: The options, in order.
- `required T value`: The chosen one.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `bool expand = false`: Whether it fills the available width.

## Its pieces

`LacquerSegment<T>(…)`: An option of a `LacquerSegmentedButton` or a `LacquerTabBar`.

- `required T value`: What it stands for.
- `required Widget label`: Its text.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; the label when null.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSegmentedButton<String>(
          segments: const [
            LacquerSegment(value: 'Week', label: Text('Week')),
            LacquerSegment(value: 'Month', label: Text('Month')),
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
