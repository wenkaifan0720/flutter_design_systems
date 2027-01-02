# Segmented control: `MacOs9SegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`MacOs9Tabs`](tabs.md) for sections with content of their own.
- [`MacOs9RadioGroup`](radio-group.md) for an answer in a form.
- [`MacOs9ToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`MacOs9SegmentedControl<T>(…)`

- `required List<MacOs9Segment<T>> segments`: The choices.
- `required T value`: The one that is chosen.
- `required ValueChanged<T>? onChanged`: Called with the new choice.
- `bool expand = false`: Whether the choices share the whole width.
- `String? semanticLabel`: What is chosen here, for screen readers.

## Its pieces

`MacOs9Segment<T>(…)`: A choice of a `MacOs9SegmentedControl` or a `MacOs9ToggleGroup`.

- `required T value`: What it stands for.
- `required String label`: Its name.
- `Widget? icon`: A picture before the name, 16 pixels wide.
- `bool showsLabel = true`: Whether the name is shown.
- `String? semanticLabel`: What a screen reader says; null for the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9SegmentedControl<String>(
          segments: const [
            MacOs9Segment(value: 'Week', label: 'Week'),
            MacOs9Segment(value: 'Month', label: 'Month'),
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
