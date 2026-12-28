# Popover

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog.md) when the app needs an answer before anything else.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cupertino.md).

## Read sharing details

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AntPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => AntButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the button.
- `content`: Builds what is on it; `close` closes it.
- `title`: A short name at its top.
- `placement`: Where it stands; across the button where there is no room.
- `width`: How wide it is at most.
- `arrow`: Whether an arrow points at the button.
- `semanticLabel`: Its name for a screen reader, where the `title` is not enough.

API: [AntPopover](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
