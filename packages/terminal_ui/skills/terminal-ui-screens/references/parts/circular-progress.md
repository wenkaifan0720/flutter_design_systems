# Circular progress: `TermSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`TermProgressBar`](linear-progress.md) when it is known how much is left.
- [`TermSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`TermGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`TermSpinner(…)`

- `Color? color`: Its colour; null takes the accent colour.
- `String? semanticLabel`: The name for a screen reader; null says "loading" in the app's language.

Used with it: [`TermButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      if (running) const TermSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      TermButton(
        label: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
