# Segmented control in Windows 95

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/windows_95.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/windows_95.md) for options that can be on together.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a reporting period

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95SegmentedControl<String>(
          segments: const [
            Win95Segment(value: 'Week', label: 'Week'),
            Win95Segment(value: 'Month', label: 'Month'),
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

void main() => runApp(
  const Win95App(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The choices.
- `value`: The one that is chosen.
- `onChanged`: Called with the new choice.
- `expand`: Whether the choices share the whole width.
- `semanticLabel`: What is chosen here, for screen readers.

API: [Win95SegmentedControl](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95SegmentedControl-class.html)

## Parameters of Win95Segment

- `value`: What it stands for.
- `label`: Its name.
- `icon`: A picture before the name, 16 pixels wide.
- `showsLabel`: Whether the name is shown.
- `semanticLabel`: What a screen reader says; null for the `label`.
- `enabled`: Whether it can be chosen.

API: [Win95Segment](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Segment-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
