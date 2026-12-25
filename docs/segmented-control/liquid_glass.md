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

- `value`: The chosen one, a key of `children`.
- `onChanged`: Called when a finger, a key or a screen reader chooses another one.
- `children`: What there is to choose from, in this order, and how it looks: a word or a small icon.
- `color`: What the chosen one lies on; white on light, a light grey on dark when null.
- `trackColor`: The trough; a soft grey when null.
- `semanticLabel`: What a screen reader calls it.
- `tabs`: Whether it changes what the page shows, rather than set a value: a screen reader then hears tabs.

API: [GlassSegmentedControl](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
