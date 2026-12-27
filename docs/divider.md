# Divider

A divider is a line between two parts of a page.

**Use it** where space alone doesn’t keep them apart.

**Use instead:**

- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header.md) for a break that needs a name.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card.md) for a part that stands by itself.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/cupertino.md).

## Read a receipt

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        const SizedBox(height: 12),
        const ApplianceDivider(),
        const SizedBox(height: 12),
        Text(delivery ? 'Total £15' : 'Total £12'),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(delivery ? 'Remove delivery' : 'Add delivery'),
          onPressed: () => setState(() => delivery = !delivery),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SplitReceipt()),
  ),
);
```

## Parameters

- `indent`: The space before it.
- `endIndent`: The space after it.
- `vertical`: Whether it runs down instead of across.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceDivider](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDivider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the delivery action. The rule itself needs no keyboard stop.
- **Screen readers.** Read Subtotal and Total in order. Their labels explain the relationship without relying on the divider.
- **Direction and type.** The horizontal rule separates the same two lines in either direction. The amount and its label grow with the text setting.
