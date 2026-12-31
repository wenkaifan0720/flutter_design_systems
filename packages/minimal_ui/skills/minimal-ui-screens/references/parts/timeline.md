# Timeline: `MinimalTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`MinimalStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`MinimalLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`MinimalTimeline(…)`

- `required List<MinimalActivity> entries`: The entries, in the order they are shown; usually the newest first.
- `Widget? emptyLabel`: Shown when there are no entries; `MinimalLocalizations.noActivity` when null.

## Its pieces

`MinimalActivity(…)`: An entry of a `MinimalTimeline`: when something happened, what, and optionally who did it.

- `required DateTime at`: When it happened.
- `required String text`: What happened.
- `String? figure`: A number, a date or an id after `text`, in Geist Mono: the `25 Sep` of `set it due 25 Sep`.
- `String? actor`: Who did it, shown first: `Ana marked done`.
- `String? detail`: A note at the end, such as `note added`.
- `MinimalTone? tone`: The colour of a dot before the text; null for none.
- `Widget? mark`: Something of your own before the text, such as a `MinimalStatusIcon.work`.
- `String? stamp`: The time as text; `MinimalFormat.stamp` of `at` when null.
- `VoidCallback? onPressed`: Called when pressed; null for an entry that can't be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`MinimalButton`](button.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTimeline(
            entries: [
              MinimalActivity(
                at: DateTime(2026, 5, 7, 10),
                text: 'Packed',
                stamp: '10 am',
              ),
              if (delivered)
                MinimalActivity(
                  at: DateTime(2026, 5, 7, 14),
                  text: 'Delivered',
                  stamp: '2 pm',
                ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
```
