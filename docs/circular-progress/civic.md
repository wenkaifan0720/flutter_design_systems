# Circular progress in Civic

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md) when it is known how much is left.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md) for a whole part of the page that is loading.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/civic.md) for a reading that isn’t a task.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Sync a folder

```dart
import 'package:civic_ui/civic_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  bool syncing = false;
  bool done = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      if (syncing)
        const CivicSpinner(label: Text('Syncing folder'))
      else
        Text(done ? 'Folder ready' : 'Folder not synced yet'),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(() {
          done = syncing;
          syncing = !syncing;
        }),
        child: Text(syncing ? 'Finish sync' : 'Start sync'),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SyncFolder()),
  ),
);
```

## Parameters

- `label`: The text; "Loading" in the app's language when null.
- `size`: The size of the spinner.

API: [CivicSpinner](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSpinner-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
