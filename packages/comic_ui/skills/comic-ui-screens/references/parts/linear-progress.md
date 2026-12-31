# Linear progress: `ComicLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`ComicCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`ComicStepProgress`](step-progress.md) for steps people take themselves.
- [`ComicMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`ComicLinearProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1; null when that isn't known.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.
- `double height = 12`: The height.

Has to be true: `value == null || value >= 0 && value <= 1`.

Used with it: [`ComicButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicLinearProgressIndicator(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
        ),
      ],
    ),
  );
}
```
