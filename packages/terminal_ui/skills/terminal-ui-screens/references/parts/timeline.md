# Timeline: `TermTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`TermSteps`](step-progress.md) for the steps of a task still to be done.
- [`TermLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`TermTimeline(…)`

- `required List<TermTimelineEntry> entries`: The entries.

## Its pieces

`TermTimelineEntry(…)`

- `required Widget title`: What happened.
- `String? time`: When it was, as text.
- `String? detail`: The text below the title.
- `TermTone tone = TermTone.neutral`: What it means, which sets its mark and its colour.
- `Widget? mark`: A mark of your own, one cell wide, such as a `TermWorkMark`; null shows the one of `tone`.

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermTimeline(
            entries: [
              const TermTimelineEntry(title: Text('Packed'), time: '10 am'),
              if (delivered)
                const TermTimelineEntry(
                  title: Text('Delivered'),
                  time: '2 pm',
                  tone: TermTone.success,
                ),
            ],
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
