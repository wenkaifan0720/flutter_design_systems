# Segmented control in Liquid Glass

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/liquid_glass.md) for options that can be on together.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a reporting period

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `value`: The chosen segment, a key of `children`.
- `onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `color`: The colour under the chosen segment.
- `trackColor`: The colour of the track.
- `semanticLabel`: The name for a screen reader.
- `tabs`: Whether it changes what the page shows, such as its sections, rather than set a value.
- `disabledChildren`: The keys of the `children` nobody can choose now.

API: [GlassSegmentedControl](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
