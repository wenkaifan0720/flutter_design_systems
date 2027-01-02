# Linear progress

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for an amount that isn’t a task.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cupertino.md).

## Track four uploads

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: AntProgress(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How much is done, from 0 to 1; null when that isn't known.
- `success`: The share that is already complete, from 0 to 1, in green.
- `status`: The state.
- `showInfo`: Whether the percentage is shown; only on a desktop when null.
- `steps`: How many blocks the bar is divided into; null for one line.
- `thickness`: The thickness; by the size when null.
- `size`: The size, on a desktop.
- `semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

API: [AntProgress](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name. Its value is read as a percentage, or in words of your own, such as "4 of 10 files".
- **Direction and type.** The bar fills from the reading start.
