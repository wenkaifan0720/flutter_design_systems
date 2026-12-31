# Timeline: `CyberdeckTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`CyberdeckStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`CyberdeckLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`CyberdeckTimeline(…)`

- `required List<CyberdeckTimelineItem> items`: The events, from the top.

## Its pieces

`CyberdeckTimelineItem(…)`: An event of a `CyberdeckTimeline`.

- `required Widget title`: What happened.
- `Widget? time`: When it happened.
- `Widget? detail`: More text below the title.
- `bool active = false`: Whether it is highlighted, such as the current one.
- `Widget? mark`: A mark in place of the usual one, such as a `CyberdeckWorkMark`.

Used with it: [`CyberdeckButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckTimeline(
            items: [
              CyberdeckTimelineItem(
                title: Text('Packed'),
                time: Text('10 am'),
                active: !delivered,
              ),
              if (delivered)
                const CyberdeckTimelineItem(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                  active: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
