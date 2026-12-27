# Circular progress in One UI

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/one_ui.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/one_ui.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/one_ui.md) for a reading that isn’t a task.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Sync a folder

Four dots go round, one of them green. With Reduce Motion they stand still. Once the end is known, OneProgressRing shows how far it has come.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  // Null while the files are counted, then how many are in; 4 is all.
  int? synced = 4;

  @override
  Widget build(BuildContext context) {
    final done = synced;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (done == null)
          const OneSpinner(semanticLabel: 'Counting files')
        else if (done < 4)
          OneProgressRing(value: done / 4, semanticLabel: 'Syncing folder'),
        Text(switch (done) {
          null => 'Counting files',
          4 => 'Folder ready',
          _ => '$done of 4 files synced',
        }),
        OneButton(
          onPressed: () => setState(
            () => synced = switch (done) {
              null => 1,
              4 => null,
              _ => done + 1,
            },
          ),
          child: Text(done == 4 ? 'Start sync' : 'Next step'),
        ),
      ],
    );
  }
}

void main() => runApp(
  const OneApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `size`: How wide the place is they go round in.
- `semanticLabel`: What is in progress, for a screen reader.

API: [OneSpinner](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Start sync and press Enter or Space. Activate Finish sync to complete the example.
- **Screen readers.** Read the current sync status and the button label. Compare how each look names the indicator while it runs.
- **Direction and type.** The short status sits beside or below the indicator according to the look. Try RTL and large type at phone width.
