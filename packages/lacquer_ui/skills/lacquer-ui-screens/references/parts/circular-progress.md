# Circular progress: `LacquerSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`LacquerProgressBar`](linear-progress.md) when it is known how much is left.
- [`LacquerSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`LacquerGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`LacquerSpinner(…)`

- `double? value`: How far it is, from 0 to 1; null lets it turn.
- `double size = 24`: The width and height.
- `Color? color`: Its colour; when null, the style's `sideColor`, or else `LacquerColors.accent`.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`LacquerButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      if (running) const LacquerSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      LacquerButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
