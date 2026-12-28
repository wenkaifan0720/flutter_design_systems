# Divider

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for a part that stands by itself.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/cupertino.md).

## Read a receipt

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SplitReceipt extends StatefulWidget {
  const SplitReceipt({super.key});
  @override
  State<SplitReceipt> createState() => _SplitReceiptState();
}

class _SplitReceiptState extends State<SplitReceipt> {
  bool delivery = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Subtotal £12'),
        const AntDivider(size: AntSize.small),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => setState(() => delivery = !delivery),
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `child`: The words in it.
- `align`: Where `child` stands.
- `dashed`: Whether the line is dashed.
- `plain`: Whether `child` looks like running text and not like a heading.
- `size`: How much room it has over and under it: 8, 16 or 24.

API: [AntDivider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
