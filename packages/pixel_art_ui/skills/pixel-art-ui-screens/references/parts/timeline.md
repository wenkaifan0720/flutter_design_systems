# Timeline: `PixelTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`PixelStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`PixelLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`PixelTimeline(…)`

- `required List<PixelTimelineEntry> entries`: The entries, in order.

## Its pieces

`PixelTimelineEntry(…)`: One entry of a `PixelTimeline`.

- `required String title`: The title.
- `String? subtitle`: A line under the title.
- `String? time`: The time or the date.
- `PixelTimelineStatus status = PixelTimelineStatus.done`: The status, which sets the mark.
- `Widget? child`: Something below the text, such as a card or a picture.
- `Widget? mark`: A mark of your own in place of the usual one, 20 wide at the normal text size, such as a `PixelWorkMark`.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelTimeline(
            entries: [
              const PixelTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const PixelTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
