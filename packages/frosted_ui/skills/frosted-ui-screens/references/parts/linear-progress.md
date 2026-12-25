# Linear progress: `FrostedLinearProgressIndicator`

A linear progress indicator shows how far a task has advanced. Use a determinate value when you know how much work is left.

## How it is made

`FrostedLinearProgressIndicator(…)`

- `required String label`: Names the task the bar measures.
- `double? value`: Completed files divided by the total.
- `String? valueLabel`: What a screen reader says of its value; null says the share done.
- `double minHeight = FrostedChromeMetrics.sliderTrack`: Minimum height of the progress track.

Used with it: [`FrostedButton`](button.md).

## Track four uploads

One of four files has finished. Complete another file to advance the indicator by a quarter. Start over after the fourth.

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
