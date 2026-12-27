# Circular progress

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for a reading that isn’t a task.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cupertino.md).

## Sync a folder

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (running) const ApplianceProgressRing(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ApplianceButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the operation while it is running.
- `size`: Sets the spinner size.
- `stroke`: Sets the ring’s stroke width.
- `value`: Sets determinate progress when a fraction is known.

API: [ApplianceProgressRing](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceProgressRing-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
