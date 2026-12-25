# Sparkline in Pixel

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md) for the figure itself.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read a five-day trend

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelSparkline(
            width: 53,
            values: requests,
            semanticLabel:
                '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: The values, oldest first.
- `semanticLabel`: What it shows and which way it goes, for a screen reader.
- `width`: Its width, in art pixels.
- `height`: Its height, in art pixels.

API: [PixelSparkline](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.
