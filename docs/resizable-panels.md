# Resizable panels

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for one view at a time.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cupertino.md).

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
- `second`: The pane after the line.
- `axis`: Whether the panes are beside each other or one above the other.
- `fraction`: The share of the first pane, from 0 to 1.
- `initialFraction`: The share of the first pane at the start, when `fraction` is null.
- `onChanged`: Called with the new share of the first pane while the line is dragged.
- `minFirst`: The smallest width or height of the first pane.
- `minSecond`: The smallest width or height of the second pane.
- `semanticLabel`: The name of the line for a screen reader.

API: [AntSplitter](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSplitter-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane is at the reading start, on the right in right-to-left text.
