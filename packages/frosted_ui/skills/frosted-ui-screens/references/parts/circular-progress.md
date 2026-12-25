# Circular progress: `FrostedCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`FrostedLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`FrostedSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`FrostedGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`FrostedCircularProgressIndicator(…)`

- `double? value`: Sets determinate progress when a fraction is known.
- `String? label`: Names the operation while it is running.
- `String? valueLabel`: What a screen reader says of its value; null says the share done.
- `double size = FrostedChromeMetrics.loadingRing`: Sets the spinner size.
- `double strokeWidth = FrostedChromeMetrics.loadingStroke`: Width of the progress ring.

Used with it: [`FrostedButton`](button.md).

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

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
