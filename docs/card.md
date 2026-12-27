# Card

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for a single figure.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/cupertino.md).

## Pin a note

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: AppliancePanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            ApplianceButton(
              child: Text(pinned ? 'Unpin' : 'Pin'),
              onPressed: () => setState(() => pinned = !pinned),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `child`: What it holds.
- `padding`: Sets the space between the frame and its content.
- `onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `semanticLabel`: What a screen reader calls a pressable plate.
- `clip`: Whether child is clipped to the plate's corners.
- `style`: Its style, over ApplianceThemeData.panelStyle.

API: [AppliancePanel](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/AppliancePanel-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the action inside the card and activate it with Enter or Space.
- **Screen readers.** Read the note, then the action. After pinning, its name changes to Unpin.
- **Direction and type.** The note and its action stay together when the leading edge changes in RTL. Try a narrow page at 200% text to see the note wrap.
