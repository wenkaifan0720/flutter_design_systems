# Timeline: `SketchTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`SketchStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`SketchLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`SketchTimeline(…)`

- `required List<SketchTimelineEntry> entries`: The entries, in order.

## Its pieces

`SketchTimelineEntry(…)`: One entry of a `SketchTimeline`.

- `required String title`: What happened.
- `String? time`: The time, as text.
- `String? body`: A second text below the title.
- `bool done = true`: Whether it has happened.
- `Widget? mark`: A small widget in place of the dot, such as a `SketchWorkMark`, 20 wide at the normal text size.

Used with it: [`SketchButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchTimeline(
            entries: [
              const SketchTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const SketchTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
