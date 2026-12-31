# Segmented control in Retro Desktop

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/retro_desktop.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/retro_desktop.md) for options that can be on together.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a reporting period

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: The buttons.
- `value`: The value of the chosen button; null for none.
- `onChanged`: Called with the new value; null disables it.

API: [RetroDesktopSegmentedButton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its words and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
