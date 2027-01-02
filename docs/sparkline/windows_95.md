# Sparkline in Windows 95

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/windows_95.md) for the figure itself.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read a five-day trend

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Sparkline(
            width: 120,
            height: 32,
            data: requests,
            semanticLabel:
                '$period daily requests: '
                '${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `data`: The numbers, oldest first.
- `semanticLabel`: What a screen reader says about it.
- `width`: Its width, or null for all the room there is.
- `height`: Its height.
- `area`: Whether the area below the line is filled.

API: [Win95Sparkline](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Sparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it takes no focus.
- **Screen readers.** Give it a description that says what the line shows, and put the figures that matter in words beside it.
- **Direction and type.** The words beside it follow the reading direction and the text size.
