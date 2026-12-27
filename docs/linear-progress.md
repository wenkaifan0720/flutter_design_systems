# Linear progress

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for an amount that isn’t a task.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/cupertino.md).

## Track four uploads

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          child: ApplianceProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: Completed files divided by the total.
- `semanticLabel`: Names the task the bar measures.
- `height`: Sets the height of the progress track.

API: [ApplianceProgressBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
