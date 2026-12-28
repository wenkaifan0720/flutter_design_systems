# Link

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button.md) for something that happens on this screen.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/cupertino.md).

## Read the guide

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => AntLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      AntPageRoute<void>(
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
                AntLink(
                  child: const Text('Back to library'),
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
  const AntApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called on a press; null turns it off.
- `child`: The words.
- `danger`: Whether it leads to something that can't be taken back: red.
- `semanticLabel`: What a screen reader says in place of its words.

API: [AntLink](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
