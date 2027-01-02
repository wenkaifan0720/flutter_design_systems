# Linear progress: `MacOs9ProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`MacOs9CircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`MacOs9StepProgress`](step-progress.md) for steps people take themselves.
- [`MacOs9Meter`](meter.md) for an amount that isn’t a task.

## How it is made

`MacOs9ProgressBar(…)`

- `required double? value`: How far the work is, from 0 to 1; null when that isn't known.
- `String? semanticLabel`: The name for a screen reader, such as "Copying".

Has to be true: `value == null || value >= 0 && value <= 1`.

Used with it: [`MacOs9Button`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          child: MacOs9ProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        MacOs9Button(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
