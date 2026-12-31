# Segmented control: `StudioSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`StudioTabBar`](tabs.md) for sections with content of their own.
- [`StudioRadioGroup`](radio-group.md) for an answer in a form.
- [`StudioToggleBank`](toggle-group.md) for options that can be on together.

## How it is made

`StudioSegmentedButton<T>(…)`

- `required List<StudioSegment<T>> segments`: The buttons, in order.
- `required T value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `bool? expand`: Whether it fills the available width; null does so in a window under 600 wide.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StudioSegment<T>(…)`: One button of a `StudioSegmentedButton`.

- `required T value`: The value it stands for.
- `required Widget label`: Its label.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSegmentedButton<String>(
          segments: const [
            StudioSegment(value: 'Week', label: Text('Week')),
            StudioSegment(value: 'Month', label: Text('Month')),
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
