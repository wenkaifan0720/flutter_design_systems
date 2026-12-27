# Circular progress in Brutalism

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/brutal.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/brutal.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/brutal.md) for a reading that isn’t a task.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Sync a folder

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      if (running) const BrutalSpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      BrutalButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the operation while it is running.
- `size`: Sets the spinner size.
- `color`: Overrides the spinner's colour.

API: [BrutalSpinner](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
