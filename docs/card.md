# Card

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a single figure.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cupertino.md).

## Pin a note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AntCard(
        title: const Text('Route note'),
        extra: AntLink(
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
        child: const Text('Meet at the west entrance.'),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `title`: The title.
- `extra`: What is at the end of the title's line, such as a link.
- `cover`: A picture over the whole width.
- `actions`: The actions at the bottom.
- `child`: The content.
- `size`: The size; on a desktop, `AntSize.small` has less space inside.
- `bordered`: Whether it has a border on a desktop; without one, it has a faint shadow, for a card on a grey page.
- `onPressed`: Called when pressed; null when the card can't be opened.

API: [AntCard](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCard-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
