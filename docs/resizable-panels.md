# Resizable panels

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for one view at a time.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cupertino.md).

## Resize the panes

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AntSplitter(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane before the line.
- `second`: The pane after it.
- `axis`: Beside one another, or one over the other.
- `fraction`: How much of the room the first has, from 0 to 1; its own state when null.
- `initialFraction`: How much it has at first, where `fraction` is null.
- `onChanged`: Called with the first pane's share while the line is dragged.
- `minFirst`: The least width or height of the first.
- `minSecond`: The least width or height of the second.
- `semanticLabel`: What a screen reader calls the line.

API: [AntSplitter](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSplitter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
