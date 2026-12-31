# Sparkline in HyperOS

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hyper.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md) for the figure itself.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read a five-day trend

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
            '$period · ${requests.first.toInt()} requests on Monday, '
            '${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 8),
          HyperSparkline(
            width: 120,
            height: 32,
            values: requests,
            semanticLabel:
                '$period daily requests: '
                '${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: The values, the oldest first.
- `semanticLabel`: The name for a screen reader; null leaves it out, for a line whose text beside it says the same.
- `width`: The width; null fills the width there is.
- `height`: The height.
- `style`: Its style, over `HyperThemeData.chartStyle`: the line (`HyperStyle.foregroundColor`).

API: [HyperSparkline](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it takes no focus.
- **Screen readers.** Give it a description that says what the line shows, and put the figures that matter in words beside it.
- **Direction and type.** The words beside it follow the reading direction and the text size.
