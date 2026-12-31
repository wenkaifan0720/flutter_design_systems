# Linear progress: `SketchProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`SketchSpinner`](circular-progress.md) for a wait of unknown length.
- [`SketchStepProgress`](step-progress.md) for steps people take themselves.
- [`SketchMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`SketchProgressBar(…)`

- `required double value`: How much is done, from 0 to 1.
- `String? semanticLabel`: The name for a screen reader.
- `Color? color`: The colour of the bar; null uses the style's `foregroundColor`, or else the accent colour.

Used with it: [`SketchButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          child: SketchProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        SketchButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
