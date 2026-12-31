# Circular progress: `ApplianceProgressRing`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`ApplianceProgressBar`](linear-progress.md) when it is known how much is left.
- [`ApplianceSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`ApplianceGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`ApplianceProgressRing(…)`

- `double? value`: How far it is, from 0 to 1; null when that isn't known.
- `String? semanticLabel`: The name for a screen reader, as what is going on.
- `double size = 32`: The diameter.
- `double stroke = 4`: The width of the line.

Has to be true: `value == null || (value >= 0 && value <= 1)`.

Used with it: [`ApplianceButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      if (running) const ApplianceProgressRing(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ApplianceButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}
```
