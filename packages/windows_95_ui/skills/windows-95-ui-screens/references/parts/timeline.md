# Timeline: `Win95Timeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`Win95StepProgress`](step-progress.md) for the steps of a task still to be done.
- [`Win95LineChart`](line-chart.md) for a value that changes over time.

## How it is made

`Win95Timeline(…)`

- `required List<Win95TimelineEntry> entries`: What happened.

## Its pieces

`Win95TimelineEntry(…)`: Something that happened, or will, in a `Win95Timeline`.

- `required Widget title`: What happened.
- `Widget? time`: When.
- `Widget? details`: More about it.
- `Win95TimelineStatus status = Win95TimelineStatus.done`: How far it is.
- `String? semanticStatus`: What a screen reader says for the `status`, if the text of the language doesn't fit.

Used with it: [`Win95Button`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Timeline(
            entries: [
              const Win95TimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const Win95TimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
