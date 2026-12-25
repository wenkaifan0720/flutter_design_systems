# Timeline in Hologram

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/hologram.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for a value that changes over time.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Track a parcel

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});

  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramTimeline(
            entries: [
              HologramTimelineEntry(
                title: 'Packed',
                time: '10 am',
                status: delivered
                    ? HologramTimelineStatus.done
                    : HologramTimelineStatus.current,
              ),
              HologramTimelineEntry(
                title: 'Delivered',
                time: delivered ? '2 pm' : null,
                status: delivered
                    ? HologramTimelineStatus.current
                    : HologramTimelineStatus.upcoming,
              ),
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The events, first to last, each a `HologramTimelineEntry`: a title, a subtitle, a time, a `HologramTimelineStatus` (done, current, upcoming), a tone and more under it.
- `style`: Overrides, over `HologramThemeData.timelineStyle`: the beam's and the nodes' light (`sideColor`) and the titles (`foregroundColor`, `textStyle`).

API: [HologramTimeline](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
