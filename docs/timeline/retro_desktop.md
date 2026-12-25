# Timeline in Retro Desktop

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/retro_desktop.md) for the steps of a task still to be done.
- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/retro_desktop.md) for a value that changes over time.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Track a parcel

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopTimeline(
              entries: [
                const RetroDesktopTimelineEntry(
                  'Packed',
                  time: '10 am',
                  done: true,
                ),
                if (delivered)
                  const RetroDesktopTimelineEntry(
                    'Delivered',
                    time: '2 pm',
                    done: true,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(delivered ? 'Reset' : 'Record delivery'),
              onPressed: () => setState(() => delivered = !delivered),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: TrackParcel()),
  ),
);
```

## Parameters

- `entries`: The steps, first to last.

API: [RetroDesktopTimeline](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTimeline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Record delivery and activate it. The dated entries can be read without stopping on each marker.
- **Screen readers.** Read the time and description for each event, then compare the list after recording delivery.
- **Direction and type.** The events stay in chronological order in RTL. At larger text sizes, check how each description lines up with its time.
