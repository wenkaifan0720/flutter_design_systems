# Linear progress: `CarbonProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`CarbonSpinner`](circular-progress.md) for a wait of unknown length.
- [`CarbonStepProgress`](step-progress.md) for steps people take themselves.
- [`CarbonMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`CarbonProgressBar(…)`

- `required double value`: How much is done, from 0 to 1.
- `String? label`: The label above it.
- `String? helperText`: The help text under it.
- `bool small = false`: Whether it is 4 high instead of 8.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `Color? color`: The colour of the filled length; null uses the style's `foregroundColor`, or the accent colour.

Used with it: [`CarbonButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        SizedBox(
          width: double.infinity,
          child: CarbonProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
