# Linear progress: `BrutalProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`BrutalSpinner`](circular-progress.md) for a wait of unknown length.
- [`BrutalStepProgress`](step-progress.md) for steps people take themselves.
- [`BrutalMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`BrutalProgressBar(…)`

- `double? value`: How far it has got, 0 to 1; null when it isn't known.
- `Color? color`: The colour of the bar; null uses that of the style, or of the text.
- `String? semanticLabel`: The name for a screen reader.
- `double? height`: The height with the border; null uses that of the style, or 16.

Used with it: [`BrutalButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          child: BrutalProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        BrutalButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```
