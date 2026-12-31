# Timeline: `KeycapTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`KeycapStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`KeycapLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`KeycapTimeline(…)`

- `required List<KeycapTimelineEntry> entries`: The entries, in order.

## Its pieces

`KeycapTimelineEntry(…)`: One entry of a `KeycapTimeline`.

- `required Widget title`: What happened.
- `Widget? detail`: A second text below the title.
- `Widget? time`: The time, as text.
- `KeycapTimelineState state = KeycapTimelineState.done`: Whether it is done, current or still to come.
- `String? semanticLabel`: The name for a screen reader, which reads the `state` after it; null reads the texts.
- `Widget? mark`: A small widget in place of the dot, such as a `KeycapWorkMark`, 20 wide at the normal text size.

Used with it: [`KeycapButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapTimeline(
            entries: [
              const KeycapTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const KeycapTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
