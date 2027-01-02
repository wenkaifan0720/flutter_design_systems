# Circular progress

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for a reading that isn’t a task.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/cupertino.md).

## Sync a folder

Use `AntSpin` when nobody knows how long it takes, and `AntProgress.circle` when the share is known.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      if (running) const AntSpin(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      AntButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `size`: The size: 14, 20 or 32; on a phone 20, 32 or 48.
- `spinning`: Whether it is shown.
- `description`: A text below it.
- `semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.
- `child`: What is loading.

API: [AntSpin](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSpin-class.html)

## Parameters of AntProgress.circle

- `value`: How much is done, from 0 to 1; null when that isn't known.
- `status`: The state.
- `showInfo`: Whether the percentage is shown; only on a desktop when null.
- `dimension`: The width of a ring, instead of that of `size`.
- `thickness`: The thickness; by the size when null.

API: [AntProgress.circle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress/circle.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
