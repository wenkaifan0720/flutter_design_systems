# Timeline: `LedgerTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`LedgerStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`LedgerMonthLine`](line-chart.md) for a value that changes over time.

## How it is made

`LedgerTimeline(…)`

- `required List<LedgerTimelineEntry> entries`: The entries, the oldest first.

## Its pieces

`LedgerTimelineEntry(…)`: An entry of a `LedgerTimeline`.

- `required String when`: When it was, as text.
- `required String title`: What happened.
- `String? note`: The text below the title.
- `LedgerTimelineState state = LedgerTimelineState.done`: Whether it is done, going on or still to come.
- `Widget? mark`: A mark of your own, such as a `LedgerWorkMark`; null shows the `state`.

Used with it: [`LedgerButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerTimeline(
            entries: [
              const LedgerTimelineEntry(when: '10 am', title: 'Packed'),
              if (delivered)
                const LedgerTimelineEntry(when: '2 pm', title: 'Delivered'),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
