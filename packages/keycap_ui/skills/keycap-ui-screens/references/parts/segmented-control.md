# Segmented control: `KeycapSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`KeycapTabBar`](tabs.md) for sections with content of their own.
- [`KeycapRadioGroup`](radio-group.md) for an answer in a form.
- [`KeycapToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`KeycapSegmentedButton<T>(…)`

- `required List<KeycapSegment<T>> segments`: The options, in order.
- `required Set<T> selected`: The values of the chosen options.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the chosen values after a press; null disables it.
- `bool multiSelectionEnabled = false`: Whether several options can be chosen.
- `bool emptySelectionAllowed = false`: Whether the last chosen option can be deselected.
- `bool? expand`: Whether it fills the available width; null does this in a window under 600 wide.
- `bool? tray`: Whether all options are on one recessed surface, where only the chosen one looks like a button; null uses `KeycapThemeData.tabTray`.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `segments.length >= 2`.

## Its pieces

`KeycapSegment<T>(…)`: An option of a `KeycapSegmentedButton`, or a tab of a `KeycapTabBar`.

- `required T value`: The value it stands for.
- `required Widget label`: The label, usually a `Text`.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSegmentedButton<String>(
          segments: const [
            KeycapSegment(value: 'Week', label: Text('Week')),
            KeycapSegment(value: 'Month', label: Text('Month')),
          ],
          semanticLabel: 'Reporting period',
          selected: {period},
          onSelectionChanged: (next) => setState(() => period = next.first),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
