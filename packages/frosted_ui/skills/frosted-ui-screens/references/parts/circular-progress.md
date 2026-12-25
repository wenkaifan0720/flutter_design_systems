# Circular progress: `FrostedCircularProgressIndicator`

A circular indicator fits a wait in a small space. Use an indeterminate spinner when a task is running and its completion time is unknown.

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
