# Circular progress in Claymorphism

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/clay.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/clay.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/clay.md) for a reading that isn’t a task.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Sync a folder

```dart
import 'package:clay_ui/clay_ui.dart';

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
      if (running) const ClaySpinner(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      ClayButton(
        child: Text(running ? 'Finish sync' : 'Start sync'),
        onPressed: () => setState(() => running = !running),
      ),
    ],
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader.
- `size`: The width and height.

API: [ClaySpinner](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClaySpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
