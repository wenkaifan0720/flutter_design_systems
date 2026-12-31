# Timeline: `WeTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`WeStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`WeLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`WeTimeline(…)`

- `required List<WeTimelineEntry> entries`: The events, from top to bottom.

## Its pieces

`WeTimelineEntry(…)`: An event in a `WeTimeline`.

- `required Widget title`: The title.
- `Widget? time`: The time or the date.
- `Widget? details`: A text below the time.
- `WeTimelineStatus status = WeTimelineStatus.done`: The status, which sets the mark.
- `Widget? mark`: Shown instead of the mark of `status`, such as a `WeTaskMark`.
- `String? semanticStatus`: The status for a screen reader.

Used with it: [`WeButton`](button.md), [`WeCard`](card.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        children: [
          WeCard(
            child: WeTimeline(
              entries: [
                const WeTimelineEntry(
                  title: Text('Packed'),
                  time: Text('10 am'),
                ),
                if (delivered)
                  const WeTimelineEntry(
                    title: Text('Delivered'),
                    time: Text('2 pm'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
