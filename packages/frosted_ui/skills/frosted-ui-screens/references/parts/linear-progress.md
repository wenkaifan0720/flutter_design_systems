# Linear progress: `FrostedLinearProgressIndicator`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`FrostedCircularProgressIndicator`](circular-progress.md) for a wait of unknown length.
- [`FrostedStepProgress`](step-progress.md) for steps people take themselves.
- [`FrostedMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`FrostedLinearProgressIndicator(…)`

- `required String label`: Its name for a screen reader.
- `double? value`: How much is done, from 0 to 1; null when it isn't known.
- `String? valueLabel`: What a screen reader reads as the value; null reads the percentage.
- `double minHeight = FrostedChromeMetrics.sliderTrack`: The height.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`FrostedButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedLinearProgressIndicator(
          value: completed / 4,
          label: 'Uploading files',
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
