# Range slider in Sketch

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/sketch.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/sketch.md) for a first and a last day.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a price range

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const RawRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          valueText: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are from $0 to $5, from $5 to $10 and so on.
  static const rooms = [
    ...[1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 < prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  for (final (i, count) in rooms.indexed)
                    Expanded(
                      child: Container(
                        height: 8.0 * count,
                        color: inside(i) ? t.colors.accent : t.colors.hairline,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SketchRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueText: (v) => '\$${v.round()}',
            onChanged: (next) => setState(() => prices = next),
          ),
          const SizedBox(height: 12),
          Text(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: The two values.
- `onChanged`: Called when a knob moves; null disables the slider.
- `min`: The smallest value.
- `max`: The largest value.
- `divisions`: How many steps it has; null moves freely.
- `minGap`: The smallest distance between the two values.
- `startLabel`: The name of the lower knob for a screen reader; null says "Minimum" in the user's language.
- `endLabel`: The name of the upper knob for a screen reader; null says "Maximum" in the user's language.
- `valueText`: Writes a value for a screen reader; null reads the number.
- `onChangeStart`: Called with the values when a drag begins, not for a press or a key.
- `onChangeEnd`: Called with the values when a drag ends, not for a press or a key.
- `style`: The style; it overrides `SketchThemeData.sliderStyle`.

API: [SketchRangeSlider](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value is at the reading start, on the right in right-to-left text.
