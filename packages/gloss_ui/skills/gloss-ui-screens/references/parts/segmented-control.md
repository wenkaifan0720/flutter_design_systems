# Segmented control: `GlossSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`GlossTabBar`](tabs.md) for sections with content of their own.
- [`GlossRadioGroup`](radio-group.md) for an answer in a form.
- [`GlossToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`GlossSegmentedButton<T>(…)`

- `required List<GlossSegment<T>> segments`: The choices, in order.
- `required T selected`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null disables the control.
- `bool? expanded`: Whether it fills its row; null does so in a window under 600 wide.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`GlossSegment<T>(…)`: One choice of a `GlossSegmentedButton`.

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? icon`: An icon before the label; an `Icon` takes the segment's size and colour.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSegmentedButton<String>(
          segments: const [
            GlossSegment(value: 'Week', label: Text('Week')),
            GlossSegment(value: 'Month', label: Text('Month')),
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
