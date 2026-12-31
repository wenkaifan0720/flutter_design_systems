# Segmented control in Frosted Glass

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/frosted.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/frosted.md) for options that can be on together.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Choose a reporting period

Tab to the period you want and press Enter to select it.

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The segments.
- `value`: The value of the selected segment.
- `onChanged`: Called with the value of the pressed segment; null disables it.

API: [FrostedSegmentedButton](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its words and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
