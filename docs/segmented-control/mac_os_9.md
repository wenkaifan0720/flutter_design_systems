# Segmented control in Mac OS 9

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/mac_os_9.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/mac_os_9.md) for options that can be on together.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a reporting period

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

void main() => runApp(
  const MacOs9App(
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

API: [MacOs9SegmentedControl](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9SegmentedControl-class.html)

## Parameters of MacOs9Segment

- `value`: What it stands for.
- `label`: Its name.
- `icon`: A picture before the name, 16 pixels wide.
- `showsLabel`: Whether the name is shown.
- `enabled`: Whether it can be chosen.

API: [MacOs9Segment](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Segment-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
