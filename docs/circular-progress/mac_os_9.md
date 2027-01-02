# Circular progress in Mac OS 9

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/mac_os_9.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/mac_os_9.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/mac_os_9.md) for a reading that isn’t a task.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Sync a folder

With a `value` it fills like a clock, otherwise its arrows turn.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        const MacOs9CircularProgressIndicator(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      MacOs9Button(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `value`: How much is done, from 0 to 1, or null if nobody knows.
- `size`: Its width and height.
- `semanticLabel`: What a screen reader calls the work.

API: [MacOs9CircularProgressIndicator](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9CircularProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
