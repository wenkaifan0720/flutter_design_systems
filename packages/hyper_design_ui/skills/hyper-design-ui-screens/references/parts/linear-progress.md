# Linear progress: `HyperProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`HyperSpinner`](circular-progress.md) for a wait of unknown length.
- [`HyperStepProgress`](step-progress.md) for steps people take themselves.
- [`HyperMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`HyperProgressBar(…)`

- `required double? value`: How much is done, from 0 to 1; null if it isn't known.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`HyperButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          child: HyperProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
