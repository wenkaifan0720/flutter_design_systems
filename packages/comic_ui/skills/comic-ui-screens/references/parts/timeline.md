# Timeline: `ComicTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`ComicStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`ComicLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`ComicTimeline(…)`

- `required List<ComicTimelineEntry> entries`: The entries, in order.

## Its pieces

`ComicTimelineEntry(title, …)`: An entry of a `ComicTimeline`.

- `Widget title`: What happened.
- `Widget? time`: The time or the date.
- `Widget? body`: More about it.
- `ComicTimelineStatus step = ComicTimelineStatus.done`: Whether it is done, current or still to come.
- `Widget? mark`: A mark of your own in place of the dot, 20 px at normal text size, such as a `ComicWorkMark`.

Used with it: [`ComicButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicTimeline(
            entries: [
              const ComicTimelineEntry(Text('Packed'), time: Text('10 am')),
              if (delivered)
                const ComicTimelineEntry(Text('Delivered'), time: Text('2 pm')),
            ],
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
