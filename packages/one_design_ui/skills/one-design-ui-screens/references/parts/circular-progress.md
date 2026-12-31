# Circular progress: `OneSpinner`

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [`OneProgressBar`](linear-progress.md) when it is known how much is left.
- [`OneSkeleton`](skeleton.md) for a whole part of the page that is loading.
- [`OneGauge`](gauge.md) for a reading that isn’t a task.

## How it is made

`OneSpinner(…)`

- `double size = 20`: The width of the circle on which they turn.
- `String? semanticLabel`: The name for a screen reader; null is "Loading" in the app's language.

## Its pieces

`OneProgressRing(…)`: A progress bar as a ring, for the place of a `OneSpinner` once the end is known.

- `required double value`: The progress, from 0 to 1.
- `double size = 23`: Its width; its line is about a sixth of that.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`OneButton`](button.md).

## Sync a folder

Start the sync. It runs until you choose Finish sync.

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
```
