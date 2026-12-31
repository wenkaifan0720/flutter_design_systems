# Segmented control: `ClaySegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ClayTabBar`](tabs.md) for sections with content of their own.
- [`ClayRadio`](radio-group.md) for an answer in a form.
- [`ClayToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ClaySegmentedButton<T>(…)`

- `required List<ClaySegment<T>> segments`: The options, two or more.
- `required T selected`: The value of the chosen option.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `bool? expanded`: Whether it fills its row; null does so in a window under 600 wide.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`ClaySegment<T>(…)`: An option of a `ClaySegmentedButton`.

- `required T value`: The value it stands for.
- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySegmentedButton<String>(
          segments: const [
            ClaySegment(value: 'Week', label: Text('Week')),
            ClaySegment(value: 'Month', label: Text('Month')),
          ],
          semanticLabel: 'Reporting period',
          selected: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
