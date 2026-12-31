# Circular progress: `CyberdeckSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`CyberdeckProgressBar`](linear-progress.md) when it is known how much is left.
- [`CyberdeckSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`CyberdeckGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`CyberdeckSpinner(…)`

- `double size = 28`: Its width.
- `Color? color`: Its colour; null takes `CyberdeckColors.fill` in dark mode and `CyberdeckColors.fillEdge` in light mode.
- `String? semanticLabel`: The name for a screen reader; null says that it is loading, in the app's language.

Has to be true: `size > 0`.

Used with it: [`CyberdeckButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      if (running) const CyberdeckSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      CyberdeckButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
