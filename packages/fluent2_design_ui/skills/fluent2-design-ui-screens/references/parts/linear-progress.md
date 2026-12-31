# Linear progress: `Fluent2ProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`Fluent2Spinner`](circular-progress.md) for a wait of unknown length.
- [`Fluent2StepProgress`](step-progress.md) for steps people take themselves.
- [`Fluent2Spinner`](meter.md) for an amount that isn’t a task.

## How it is made

`Fluent2ProgressBar(…)`

- `double? value`: How far it is, from 0 to `max`; null when that isn't known.
- `double max = 1`: The value at which the bar is full.
- `Fluent2ProgressThickness thickness = Fluent2ProgressThickness.medium`: The thickness.
- `Fluent2ProgressShape shape = Fluent2ProgressShape.rounded`: The ends.
- `Fluent2ProgressColor color = Fluent2ProgressColor.brand`: The colour.
- `Widget? label`: The label above the bar.
- `Widget? hint`: A small text below the bar, such as "6.2 GB of 10 GB".
- `String? semanticLabel`: The name for a screen reader; when null `label`, or else "Progress".

Has to be true: `max > 0`; `value == null || (value >= 0 && value <= max)`.

## Its pieces

`Fluent2ProgressColor`: `brand`, `success`, `warning`, `error`

`Fluent2ProgressShape`: `rounded`, `square`

`Fluent2ProgressThickness`: `medium`, `large`

Used with it: [`Fluent2Button`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2ProgressBar(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
