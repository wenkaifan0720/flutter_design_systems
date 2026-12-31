# Circular progress: `AuroraSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`AuroraProgressBar`](linear-progress.md) when it is known how much is left.
- [`AuroraSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`AuroraGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`AuroraSpinner(…)`

- `double size = 20`: Its width.
- `String? semanticLabel`: The name for a screen reader; null is "Loading" in the app's language.

Used with it: [`AuroraButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      if (running) const AuroraSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      AuroraButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
