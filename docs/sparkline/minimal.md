# Sparkline in Minimal

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/minimal.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/minimal.md) for the figure itself.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read a five-day trend

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
            child: MinimalSparkline(
              requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `data`: The values, oldest first.
- `semanticLabel`: The name for a screen reader; null hides it from one.
- `height`: Its height; null uses the style's size, or 40.
- `area`: Whether the area under the line has a light tint.

API: [MinimalSparkline](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it takes no focus.
- **Screen readers.** Give it a description that says what the line shows, and put the figures that matter in words beside it.
- **Direction and type.** The words beside it follow the reading direction and the text size.
