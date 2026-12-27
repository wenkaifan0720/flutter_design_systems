# Circular progress in Frosted Glass

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/frosted.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/frosted.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/frosted.md) for a reading that isn’t a task.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Sync a folder

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        const FrostedCircularProgressIndicator(label: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      FrostedButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `label`: Names the operation while it is running.
- `size`: Sets the spinner size.
- `value`: Sets determinate progress when a fraction is known.
- `strokeWidth`: Width of the progress ring.

API: [FrostedCircularProgressIndicator](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedCircularProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
