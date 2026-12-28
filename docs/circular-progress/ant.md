# Circular progress in Ant Design

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ant.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ant.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ant.md) for a reading that isn’t a task.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Sync a folder

Use `AntSpin` where nobody knows how long it takes, and `AntProgress.circle` where the share is known.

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

- `size`: How large it is: 14, 20 or 32.
- `spinning`: Whether it shows, for one over a `child`.
- `description`: Words under it.
- `semanticLabel`: What a screen reader calls it; the localized "Loading" when null.
- `child`: What waits.

API: [AntSpin](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSpin-class.html)

## Parameters of AntProgress.circle

- `value`: How far it has come, 0 to 1; null when nobody knows.
- `status`: How it stands; `AntProgressStatus.success` once it is full when null.
- `showInfo`: Whether the share stands beside it, or in it; on a computer when null.
- `dimension`: How wide a ring is, where `size` does not fit.
- `thickness`: How thick the line is; by its size when null.

API: [AntProgress.circle](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress/circle.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
