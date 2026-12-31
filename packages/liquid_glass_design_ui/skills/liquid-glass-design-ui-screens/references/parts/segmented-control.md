# Segmented control: `GlassSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`GlassRadioGroup`](radio-group.md) for an answer in a form.
- [`GlassToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`GlassSegmentedControl<T>(…)`

- `required T value`: The chosen segment, a key of `children`.
- `required ValueChanged<T>? onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `required Map<T, Widget> children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `Color? color`: The colour under the chosen segment.
- `Color? trackColor`: The colour of the track.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: The name for a screen reader.
- `bool tabs = false`: Whether it changes what the page shows, such as its sections, rather than set a value.
- `Set<T> disabledChildren = const {}`: The keys of the `children` nobody can choose now.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSegmentedControl<String>(
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
          children: const {'Week': Text('Week'), 'Month': Text('Month')},
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
