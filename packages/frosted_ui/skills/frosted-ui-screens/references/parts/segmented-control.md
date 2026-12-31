# Segmented control: `FrostedSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`FrostedTabBar`](tabs.md) for sections with content of their own.
- [`FrostedRadioGroup`](radio-group.md) for an answer in a form.
- [`FrostedToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`FrostedSegmentedButton<T>(…)`

- `required List<FrostedButtonSegment<T>> segments`: The segments.
- `required T value`: The value of the selected segment.
- `required ValueChanged<T>? onChanged`: Called with the value of the pressed segment; null disables it.
- `required String label`: Its name for a screen reader, shown above it with `labelled`.
- `bool fill = false`: Whether it is as wide as the space, as a field of a form, and the segments share the width.
- `bool labelled = false`: Whether `label` is shown above it.

## Its pieces

`FrostedButtonSegment<T>(value, label)`: A segment of a `FrostedSegmentedButton`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedSegmentedButton<String>(
          segments: const [
            FrostedButtonSegment('Week', Text('Week')),
            FrostedButtonSegment('Month', Text('Month')),
          ],
          label: 'Reporting period',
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
