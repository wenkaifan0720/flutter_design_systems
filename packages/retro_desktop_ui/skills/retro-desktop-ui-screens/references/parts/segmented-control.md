# Segmented control: `RetroDesktopSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`RetroDesktopTabBar`](tabs.md) for sections with content of their own.
- [`RetroDesktopRadioGroup`](radio-group.md) for an answer in a form.
- [`RetroDesktopToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`RetroDesktopSegmentedButton<T>(…)`

- `required Widget label`: The label above it.
- `required List<RetroDesktopButtonSegment<T>> segments`: The buttons.
- `T? value`: The value of the chosen button; null for none.
- `ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `bool showLabel = true`: Whether the label is shown; a screen reader reads it always.
- `double rowSegmentWidth = 120`: The least width of each button in a row with other controls.

## Its pieces

`RetroDesktopButtonSegment<T>(value, label, …)`: A button of a `RetroDesktopSegmentedButton`.

- `T value`: Its value.
- `String label`: Its label.
- `Widget? icon`: The icon before its label.
- `String? name`: The name for a screen reader; null reads the `label`.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSegmentedButton<String>(
            segments: const [
              RetroDesktopButtonSegment('Week', 'Week'),
              RetroDesktopButtonSegment('Month', 'Month'),
            ],
            label: Text('Reporting period'),
            value: period,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text('Report period: $period'),
        ],
      ),
    ),
  );
}
```
