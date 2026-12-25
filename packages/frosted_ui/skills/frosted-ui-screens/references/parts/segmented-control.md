# Segmented control: `FrostedSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`FrostedTabBar`](tabs.md) for sections with content of their own.
- [`FrostedRadioGroup`](radio-group.md) for an answer in a form.
- [`FrostedToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`FrostedSegmentedButton<T>(…)`

- `required List<FrostedButtonSegment<T>> segments`: Available reporting periods in reading order.
- `required T value`: Period currently selected.
- `required ValueChanged<T>? onChanged`: Receives the chosen period.
- `required String label`: What a screen reader calls the control (Range, When, Split).
- `bool fill = false`: Whether the pill is a form field: the pill takes the field's width at every size, as a form's other fields do (it stands as tall either way: the theme's medium control height, `FrostedControlHeights`).
- `bool labelled = false`: Whether `label` is written over the pill as a field's label (When, Split).

## Its pieces

`FrostedButtonSegment<T>(value, label)`

- `T value`: What choosing it sets.
- `Widget label`: The segment's words.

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
