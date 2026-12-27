# Resizable panels

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for one view at a time.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/cupertino.md).

## Resize the panes

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ApplianceSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane.
- `second`: The second pane.
- `axis`: Side by side (Axis.horizontal) or stacked.
- `fraction`: The first pane's share, when you hold it.
- `initialFraction`: The first pane's share to start with.
- `onChanged`: Called with the first pane's new share.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `semanticLabel`: The grip's name for a screen reader.

API: [ApplianceSplitView](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
