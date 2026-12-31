# Circular progress: `WeSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`WeProgressBar`](linear-progress.md) when it is known how much is left.
- [`WeSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`WeGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`WeSpinner(…)`

- `double size = 20`: The width.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

Used with it: [`WeButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      if (running) const WeSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      WeButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
