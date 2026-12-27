# Counter

A counter rolls from one number to the next, digit by digit.

**Use it** for a number that changes in front of the reader, such as a total or a score.

**Use instead:**

- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a figure with its name and its change over time.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge.md) for a small number beside a name.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/counter/cupertino.md).

## Choose tickets

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChooseTickets extends StatefulWidget {
  const ChooseTickets({super.key});
  @override
  State<ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('Tickets'),
              ApplianceCounter(value: tickets),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text('To pay'),
              ApplianceCounter(
                value: tickets * 14,
                format: (euros) => '€$euros',
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              ApplianceButton(
                onPressed: tickets == 1
                    ? null
                    : () => setState(() => tickets--),
                child: const Text('Fewer'),
              ),
              ApplianceButton.filled(
                onPressed: () => setState(() => tickets++),
                child: const Text('More'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChooseTickets()),
  ),
);
```

## Parameters

- `value`: The number it goes to.
- `format`: Writes the number, with a currency or a unit.

API: [ApplianceCounter](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCounter-class.html)

## Shared behaviour

- **Keyboard and focus.** A counter is a readout and takes no focus.
- **Screen readers.** The new number is there at once and is read once, never the digits on their way.
- **Motion.** With Reduce Motion the new number is there at once.
- **Direction and type.** A number with units stands as it does in a sentence of the reader's language, and `format` writes it with that language's digits.
