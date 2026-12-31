# Circular progress: `CivicSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`CivicProgressBar`](linear-progress.md) when it is known how much is left.
- [`CivicSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`CivicGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`CivicSpinner(…)`

- `Widget? label`: The text; "Loading" in the app's language when null.
- `double size = 24`: The size of the spinner.

Used with it: [`CivicButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:civic_ui/civic_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool syncing = false;
  bool done = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      if (syncing)
        const CivicSpinner(label: Text('Syncing folder'))
      else
        Text(done ? 'Folder ready' : 'Folder not synced yet'),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(() {
          done = syncing;
          syncing = !syncing;
        }),
        child: Text(syncing ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
