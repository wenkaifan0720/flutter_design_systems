# Timeline: `MacOs9Timeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`MacOs9StepProgress`](step-progress.md) for the steps of a task still to be done.
- [`MacOs9LineChart`](line-chart.md) for a value that changes over time.

## How it is made

`MacOs9Timeline(…)`

- `required List<MacOs9TimelineEntry> entries`: What happened.

## Its pieces

`MacOs9TimelineEntry(…)`: Something that happened, or will, in a `MacOs9Timeline`.

- `required Widget title`: What happened.
- `Widget? time`: When.
- `Widget? details`: More about it.
- `MacOs9TimelineStatus status = MacOs9TimelineStatus.done`: How far it is.
- `String? semanticStatus`: What a screen reader says for the `status`; null says it in the user's language.

Used with it: [`MacOs9Button`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Timeline(
            entries: [
              const MacOs9TimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const MacOs9TimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
```
