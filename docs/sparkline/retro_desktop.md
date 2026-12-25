# Sparkline in Retro Desktop

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/retro_desktop.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md) for the figure itself.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read a five-day trend

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  String get period => alternate ? 'Week 2' : 'Week 1';

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 106,
              child: RetroDesktopSparkline(
                values: requests,
                semanticLabel: '$period daily requests',
              ),
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show Week 1' : 'Show Week 2'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: Daily counts in chronological order.
- `semanticLabel`: Names the series and period.
- `width`: Sets the width of the small plot.
- `height`: Sets the height of the small plot.

API: [RetroDesktopSparkline](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.
