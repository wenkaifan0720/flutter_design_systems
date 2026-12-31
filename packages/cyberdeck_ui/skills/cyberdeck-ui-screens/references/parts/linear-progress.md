# Linear progress: `CyberdeckProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`CyberdeckSpinner`](circular-progress.md) for a wait of unknown length.
- [`CyberdeckStepProgress`](step-progress.md) for steps people take themselves.
- [`CyberdeckMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`CyberdeckProgressBar(…)`

- `required double value`: How much is done, from 0 to 1.
- `String? semanticLabel`: The name for a screen reader.
- `Color? color`: The colour of what is done; null takes that of the style.

Used with it: [`CyberdeckButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          child: CyberdeckProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
