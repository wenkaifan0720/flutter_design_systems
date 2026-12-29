# Segmented control in Comic

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/comic.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/comic.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/comic.md) for options that can be on together.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Choose a reporting period

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSegmentedButton<String>(
          segments: const [
            ComicButtonSegment('Week', 'Week'),
            ComicButtonSegment('Month', 'Month'),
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
  const ComicApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: Available reporting periods in reading order.
- `value`: Period currently selected.
- `onChanged`: Receives the chosen period.

API: [ComicSegmentedButton](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its words and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
