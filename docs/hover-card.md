# Hover card

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for something people open with a press.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/hover-card/cupertino.md).

## Preview a file owner

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntPopover.hover(
        width: 200,
        content: (_, _) => const Text('Design lead in Toronto.'),
        child: AntLink(
          onPressed: () => setState(() => showProfile = !showProfile),
          child: const Text('Mara Chen'),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `content`: Builds the content.
- `child`: The widget it opens from, for `AntPopover.hover`.
- `title`: The title.
- `placement`: The side of the button where it opens, or the other side without space there.
- `width`: The largest width.
- `arrow`: Whether it has an arrow to the button.

API: [AntPopover.hover](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPopover/hover.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
