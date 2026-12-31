# Timeline: `BrutalTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`BrutalStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`BrutalLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`BrutalTimeline(…)`

- `required List<BrutalTimelineEntry> entries`: The entries.

## Its pieces

`BrutalTimelineEntry(…)`: An entry of a `BrutalTimeline`.

- `required Widget title`: The title.
- `Widget? time`: The time, above the title.
- `Widget? body`: More text below the title.
- `bool done = false`: Whether it is done.
- `Widget? mark`: A small mark instead of the square, such as a `BrutalWorkMark`, 20 wide at the normal text size.

Used with it: [`BrutalButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalTimeline(
            entries: [
              const BrutalTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
                done: true,
              ),
              if (delivered)
                const BrutalTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  done: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
