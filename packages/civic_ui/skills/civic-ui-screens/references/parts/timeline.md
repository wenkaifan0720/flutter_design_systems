# Timeline: `CivicTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CivicStepIndicator`](step-progress.md) for the steps of a task still to be done.
- [`CivicLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CivicTimeline(…)`

- `required List<CivicTimelineEntry> entries`: The events, from top to bottom, usually with the newest one first.

## Its pieces

`CivicTimelineEntry(…)`: An event in a `CivicTimeline`.

- `required String title`: The title, such as "Application received".
- `required String date`: The date as text, such as "3 November 2026, 10:42am".
- `Widget? child`: Something below the date, such as a text or a link.
- `Widget? mark`: Shown instead of the dot, such as a `CivicWorkMark`; the dot when null.

Used with it: [`CivicButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicTimeline(
            entries: [
              const CivicTimelineEntry(title: 'Packed', date: '10 am'),
              if (delivered)
                const CivicTimelineEntry(title: 'Delivered', date: '2 pm'),
            ],
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
