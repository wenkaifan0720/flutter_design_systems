# Linear progress: `HologramProgress`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`HologramSpinner`](circular-progress.md) for a wait of unknown length.
- [`HologramStepProgress`](step-progress.md) for steps people take themselves.
- [`HologramMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`HologramProgress(…)`

- `double? value`: How much is done, 0 to 1; null while it isn't known.
- `HologramTone? tone`: The status whose colour it has.
- `String? semanticLabel`: The name for a screen reader.
- `double height = 6`: The height of the bar.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramProgress(
          value: completed / 4,
          semanticLabel: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
