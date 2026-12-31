# Segmented control: `ExpressiveSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ExpressiveTabBar`](tabs.md) for sections with content of their own.
- [`ExpressiveRadioGroup`](radio-group.md) for an answer in a form.
- [`ExpressiveToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ExpressiveSegmentedButton<T>(…)`

- `required List<ExpressiveButtonSegment<T>> segments`: The options, in order.
- `required T? value`: The value of the chosen option; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The kind of its buttons.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `bool? expand`: Whether it fills the available width; null does so in a window under 600 wide.

## Its pieces

`ExpressiveButtonSegment<T>(value, label, …)`: One option of an `ExpressiveSegmentedButton`.

- `T value`: The value it stands for.
- `Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Reporting period',
          child: ExpressiveSegmentedButton<String>(
            segments: const [
              ExpressiveButtonSegment('Week', Text('Week')),
              ExpressiveButtonSegment('Month', Text('Month')),
            ],
            value: period,
            onChanged: (next) => setState(() => period = next),
          ),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
