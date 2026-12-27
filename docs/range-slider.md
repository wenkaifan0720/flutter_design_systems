# Range slider

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker.md) for a first and a last day.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/cupertino.md).

## Choose a price range

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    final t = context.applianceTheme;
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
                        color: inside(i) ? t.colors.signal : t.colors.slot,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ApplianceRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            onChanged: (next) => setState(() => prices = next),
            semanticFormatterCallback: (price) => '\$${price.round()}',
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
  const ApplianceApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: Lower and upper prices on the track.
- `max`: Largest allowed price.
- `startLabel`: Names the lower price.
- `endLabel`: Names the upper price.
- `semanticFormatterCallback`: Announces each price in dollars.
- `onChanged`: Receives the updated bounds.

API: [ApplianceRangeSlider](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
