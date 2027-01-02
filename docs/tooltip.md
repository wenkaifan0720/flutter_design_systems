# Tooltip

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field.md) for help with filling in a field.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cupertino.md).

## Explain a bookmark

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => AntTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: AntButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text, which a screen reader says too.
- `richMessage`: Shown instead of `message`.
- `placement`: The side of the control where it opens, or the other side without space there.
- `hue`: The colour; dark when null.
- `wait`: How long the pointer must stay on the control.
- `child`: The control.

API: [AntTooltip](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
