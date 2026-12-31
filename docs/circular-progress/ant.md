# Circular progress in Ant Design

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ant.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ant.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ant.md) for a reading that isn’t a task.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Sync a folder

Use `AntSpin` when nobody knows how long it takes, and `AntProgress.circle` when the share is known.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      if (running) const AntSpin(semanticLabel: 'Syncing folder'),
      Text(running ? 'Syncing folder' : 'Folder ready'),
      AntButton(
        onPressed: () => setState(() => running = !running),
        child: Text(running ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `size`: The size: 14, 20 or 32; on a phone 20, 32 or 48.
- `spinning`: Whether it is shown.
- `description`: A text below it.
- `semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.
- `child`: What is loading.

API: [AntSpin](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSpin-class.html)

## Parameters of AntProgress.circle

- `value`: How much is done, from 0 to 1; null when that isn't known.
- `status`: The state.
- `showInfo`: Whether the percentage is shown; only on a desktop when null.
- `dimension`: The width of a ring, instead of that of `size`.
- `thickness`: The thickness; by the size when null.

API: [AntProgress.circle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress/circle.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
