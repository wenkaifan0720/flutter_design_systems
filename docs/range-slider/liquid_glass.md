# Range slider in Liquid Glass

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/liquid_glass.md) for a first and a last day.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a price range

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassRangeSlider(
          values: prices,
          max: 100,
          step: 5,
          minGap: 5,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (price) => '\$${price.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    final accent = GlassScope.accentOf(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: EdgeInsets.symmetric(
              horizontal: GlassDevice.of(context) == GlassDevice.desktop
                  ? 10
                  : 19,
            ),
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
                        color: inside(i)
                            ? accent
                            : accent.withValues(alpha: .2),
                      ),
                    ),
                ],
              ),
            ),
          ),
          GlassRangeSlider(
            values: prices,
            max: 100,
            step: 5,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            semanticFormatterCallback: (price) => '\$${price.round()}',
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
  const GlassApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: Where the two knobs are, from `min` to `max`.
- `onChanged`: Called while a knob is pulled, and once more with where it will rest; also for keys and screen readers.
- `onChangeEnd`: Called with the values when a knob is touched, and when it is let go.
- `min`: The values at the two ends.
- `max`: The values at the two ends.
- `minGap`: How close the two values may come.
- `step`: How far the values a knob can rest on are apart, and how far an arrow key or a screen reader goes at once, as `GlassSlider.step`.
- `ticks`: Marks under the line, as `GlassSlider.ticks`; none when null.
- `startLabel`: What a screen reader calls the lower knob.
- `endLabel`: What a screen reader calls the upper knob.
- `semanticFormatterCallback`: How a screen reader says a value; as a share of the way in percent when null.
- `spanLabel`: Words above the span while a knob is pulled, such as "3 nights"; none when null.

API: [GlassRangeSlider](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value is at the reading start, on the right in right-to-left text.
