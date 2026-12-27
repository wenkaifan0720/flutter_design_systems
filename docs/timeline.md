# Timeline

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for a value that changes over time.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/cupertino.md).

## Track a parcel

```dart
import 'package:appliance_ui/appliance_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});
  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApplianceTimeline(
            entries: [
              const ApplianceTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const ApplianceTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The entries.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceTimeline](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
