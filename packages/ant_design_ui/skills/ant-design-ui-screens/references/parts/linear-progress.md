# Linear progress: `AntProgress`

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [`AntSpin`](circular-progress.md) for a wait of unknown length.
- [`AntSteps`](step-progress.md) for steps people take themselves.
- [`AntMeter`](meter.md) for an amount that isn’t a task.

## How it is made

`AntProgress(…)`

- `required double? value`: How much is done, from 0 to 1; null when that isn't known.
- `double? success`: The share that is already complete, from 0 to 1, in green.
- `AntProgressStatus? status`: The state.
- `bool? showInfo`: Whether the percentage is shown; only on a desktop when null.
- `AntSize size = AntSize.middle`: The size, on a desktop.
- `double? thickness`: The thickness; by the size when null.
- `int? steps`: How many blocks the bar is divided into; null for one line.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.
- `Widget? info`: What is shown instead of the percentage.

`AntProgress.circle(…)`: A ring with `value`, from 0 to 1. Also takes `double? dimension`. Without `steps`.

`AntProgress.dashboard(…)`: A ring that is open at the bottom, with `value` from 0 to 1. Also takes `double? dimension`. Without `steps`.

## Its pieces

`AntProgressStatus`: `normal`, `active`, `success`, `exception`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Track four uploads

One of four files has finished. Finish another file, and the bar fills by a quarter. After the fourth you can start again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          child: AntProgress(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const SizedBox(height: 12),
        Text('Uploaded $completed of 4 files'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
```
