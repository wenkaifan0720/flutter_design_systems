# Timeline: `CarbonTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CarbonStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`CarbonLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CarbonTimeline(…)`

- `required List<CarbonTimelineEntry> entries`: The events, oldest first.

## Its pieces

`CarbonTimelineEntry(…)`: An event in a `CarbonTimeline`.

- `required String title`: What happened.
- `String? time`: When it happened, as a text.
- `String? body`: A second text below the title.
- `bool done = true`: Whether it has happened: its square is filled.
- `Widget? mark`: Something in place of the square, such as a `CarbonWorkMark`.

Used with it: [`CarbonButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonTimeline(
            entries: [
              const CarbonTimelineEntry(title: 'Packed', time: '10 am'),
              if (delivered)
                const CarbonTimelineEntry(title: 'Delivered', time: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
