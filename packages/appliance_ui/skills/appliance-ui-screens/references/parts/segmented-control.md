# Segmented control: `ApplianceSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ApplianceTabBar`](tabs.md) for sections with content of their own.
- [`ApplianceRadio`](radio-group.md) for an answer in a form.
- [`ApplianceToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ApplianceSegmentedButton<T>(…)`

- `required List<ApplianceSegment<T>> segments`: The buttons, in order.
- `required T value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `bool? expand`: Whether it fills the available width; null does so in a window under 600 wide.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `segments.length >= 2`.

## Its pieces

`ApplianceSegment<T>(…)`: A button of an `ApplianceSegmentedButton`, or a tab of an `ApplianceTabBar`.

- `required T value`: The value it stands for.
- `required Widget label`: The label: a `Text` or any widget.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: A small widget after the label, as an `ApplianceBadge` with a number.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSegmentedButton<String>(
          segments: const [
            ApplianceSegment(value: 'Week', label: Text('Week')),
            ApplianceSegment(value: 'Month', label: Text('Month')),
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
