# Circular progress: `NeumorphicCircularProgressIndicator`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`NeumorphicLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`NeumorphicSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`NeumorphicGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`NeumorphicCircularProgressIndicator(…)`

- `double? value`: How far it is, from 0 to 1; null if it isn't known.
- `String? semanticLabel`: The name for a screen reader; null says "Loading" in the user's language.
- `Color? color`: The colour; null uses the style's `backgroundColor`, or else the accent colour.
- `double size = 28`: The width and height.

Has to be true: `(value ?? 0) >= 0 && (value ?? 0) <= 1`; `size > 0`.

Used with it: [`NeumorphicButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        const NeumorphicCircularProgressIndicator(
          semanticLabel: 'Syncing folder',
        ),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      NeumorphicButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
