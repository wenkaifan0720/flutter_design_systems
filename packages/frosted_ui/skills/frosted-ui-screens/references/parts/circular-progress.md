# Circular progress: `FrostedCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`FrostedLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`FrostedSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`FrostedGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`FrostedCircularProgressIndicator(…)`

- `double? value`: How much is done, from 0 to 1; null when it isn't known.
- `String? label`: Its name for a screen reader; null reads "Loading".
- `String? valueLabel`: What a screen reader reads as the value; null reads the percentage.
- `double size = FrostedChromeMetrics.loadingRing`: The width of the ring.
- `double strokeWidth = FrostedChromeMetrics.loadingStroke`: The width of its line.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`FrostedButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool running = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (running)
        const FrostedCircularProgressIndicator(label: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      FrostedButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
