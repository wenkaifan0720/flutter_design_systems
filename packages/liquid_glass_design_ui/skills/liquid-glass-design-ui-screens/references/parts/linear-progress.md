# Linear progress: `GlassProgressBar`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`GlassSpinner`](circular-progress.md) for a wait of unknown length.
- [`GlassStepProgress`](step-progress.md) for steps people take themselves.
- [`GlassMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`GlassProgressBar(…)`

- `required double value`: How much is done, from 0 to 1.
- `Widget? label`: What is going on, above the bar.
- `Widget? valueLabel`: How far it is, below the bar, smaller and grey.
- `String? semanticLabel`: What a screen reader says for it, before the `label`.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `value >= 0 && value <= 1`.

Used with it: [`GlassButton`](button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassProgressBar(
          value: completed / 4,
          label: const Text('Uploading files'),
          valueLabel: Text('$completed of 4 files'),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
