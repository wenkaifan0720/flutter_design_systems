# Segmented control: `MinimalSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`MinimalTabBar`](tabs.md) for sections with content of their own.
- [`MinimalRadioGroup`](radio-group.md) for an answer in a form.
- [`MinimalToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`MinimalSegmentedButton<T>(…)`

- `required List<MinimalButtonSegment<T>> segments`: The segments, two to four.
- `required T value`: The value of the selected segment.
- `ValueChanged<T>? onChanged`: Called with the value of the segment pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `bool small = false`: Whether it is 28 high instead of 32, for a toolbar.
- `bool expand = true`: Whether it fills the width, up to `MinimalLayout.controlMax` on a window wider than a phone; otherwise it is as wide as its labels.

## Its pieces

`MinimalButtonSegment<T>(value, label, …)`: A segment of a `MinimalSegmentedButton`.

- `T value`: Its value.
- `Widget label`: The label: one short word.
- `Widget? icon`: An icon before the label.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSegmentedButton<String>(
          segments: const [
            MinimalButtonSegment('Week', Text('Week')),
            MinimalButtonSegment('Month', Text('Month')),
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
