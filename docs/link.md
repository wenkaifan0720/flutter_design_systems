# Link

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for something that happens on this screen.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/cupertino.md).

## Read the guide

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => ApplianceLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      AppliancePageRoute<void>(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Borrow a book for up to three weeks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ApplianceLink(
                  Text('Back to library'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `label`: Destination name shown to the reader.
- `onPressed`: Opens the guide or returns to the library.

API: [ApplianceLink](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
