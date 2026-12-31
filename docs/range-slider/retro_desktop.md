# Range slider in Retro Desktop

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/retro_desktop.md) for a first and a last day.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a price range

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            label: Text('Price'),
            onChanged: (next) => setState(() => prices = next),
            valueLabel: (price) => '\$${price.round()}',
          ),
          const SizedBox(height: 12),
          Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    final t = RetroDesktopTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: RetroDesktopSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              // Half a thumb: each bar stands above its own prices.
              padding: const EdgeInsets.symmetric(horizontal: 10),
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
                              ? t.colors.highlight
                              : t.colors.platinumDark,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            RetroDesktopRangeSlider(
              values: prices,
              max: 100,
              divisions: 20,
              label: Text('Price'),
              valueLabel: (price) => '\$${price.round()}',
              onChanged: (next) => setState(() => prices = next),
            ),
            const SizedBox(height: 12),
            Text(
              '$found rooms, '
              '\$${prices.start.round()} to \$${prices.end.round()}',
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: The two values.
- `max`: The greatest value.
- `valueLabel`: Writes a value for a screen reader; null writes the number.
- `label`: The label above it.
- `onChanged`: Called with the new values; null disables it.

API: [RetroDesktopRangeSlider](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value stands at the reading start, on the right in right-to-left text.
