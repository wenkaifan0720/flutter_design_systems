# Circular progress: `Fluent2Spinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) when it is known how much is left.
- [`Fluent2Skeleton`](skeleton.md) for a whole part of the page that is loading.
- [`Fluent2Gauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`Fluent2Spinner(…)`

- `Fluent2SpinnerSize size = Fluent2SpinnerSize.medium`: Fluent's `size`: how large it turns.
- `Widget? label`: The text next to the ring; when null, a screen reader says "Loading" in the app's language.
- `bool below = true`: Whether the label is below the ring; false puts it after the ring.
- `bool inverted = false`: Whether it is on the brand colour, which makes it light.
- `double? value`: How far it is, from 0 to 1; null lets it turn.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

## Its pieces

`Fluent2SpinnerSize`: `extraTiny`, `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`, `huge`

Used with it: [`Fluent2Button`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      if (running) const Fluent2Spinner(label: Text('Syncing folder')),
      if (!running) const Text('Folder ready'),
      Fluent2Button(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}
```
