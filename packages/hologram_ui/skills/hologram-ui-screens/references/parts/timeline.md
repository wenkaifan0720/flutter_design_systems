# Timeline: `HologramTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`HologramStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`HologramLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`HologramTimeline(…)`

- `required List<HologramTimelineEntry> entries`: The entries, from first to last.

## Its pieces

`HologramTimelineEntry(…)`: An entry of a `HologramTimeline`.

- `required String title`: The title.
- `String? subtitle`: The text below the title.
- `String? time`: The time, at the end of the title, or below it when there is no room.
- `HologramTimelineStatus status = HologramTimelineStatus.done`: The state of the entry.
- `HologramTone? tone`: The status whose colour the dot has.
- `Widget? child`: More content below the text.
- `Widget? mark`: A small widget instead of the dot, 20 wide, such as a `HologramWorkMark`.

`HologramTimelineStatus`: `done`, `current`, `upcoming`

Used with it: [`HologramButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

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
```
