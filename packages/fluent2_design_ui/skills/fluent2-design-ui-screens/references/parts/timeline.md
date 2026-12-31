# Timeline: `Fluent2Timeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`Fluent2StepProgress`](step-progress.md) for the steps of a task still to be done.
- [`Fluent2LineChart`](line-chart.md) for a value that changes over time.

## How it is made

`Fluent2Timeline(…)`

- `required List<Fluent2TimelineEntry> entries`: The events, in order.

## Its pieces

`Fluent2TimelineEntry(…)`: An event of a `Fluent2Timeline`.

- `Widget? titleWidget`: Shown instead of `title`.
- `required String title`: What happened.
- `Widget? time`: When it happened.
- `Widget? body`: More about it, below the title.
- `Widget? icon`: The icon; when null, the one for `tone`.
- `Fluent2Tone? tone`: The kind of event, for the colour and the icon; grey when null.
- `Widget? mark`: Shown instead of the round icon, such as a `Fluent2StatusGlyph.work`.

Used with it: [`Fluent2Button`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Timeline(
            entries: [
              const Fluent2TimelineEntry(title: 'Packed', time: Text('10 am')),
              if (delivered)
                const Fluent2TimelineEntry(
                  title: 'Delivered',
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
