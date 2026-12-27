# Hover card

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for something people open with a press.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/cupertino.md).

## Preview a file owner

```dart
import 'package:appliance_ui/appliance_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ApplianceHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: ApplianceLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The named link that anchors the preview.
- `card`: Supplies the profile information shown on hover.
- `width`: Maximum width of the preview.

API: [ApplianceHoverCard](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
