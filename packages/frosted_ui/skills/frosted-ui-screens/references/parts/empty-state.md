# Empty state: `FrostedEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`FrostedStatusView`](status-view.md) when something went wrong.
- [`FrostedSkeleton`](skeleton.md) while the content is loading.

## How it is made

`FrostedEmptyState(…)`

- `required Widget title`: The title.
- `Widget? body`: A sentence below the title.
- `Widget? actionLabel`: The label of the button; null leaves the button out.
- `Widget? actionIcon`: The icon of the button.
- `VoidCallback? onAction`: Called by the button; null disables it.
- `Key? actionKey`: The key of the button.

Used with it: [`FrostedButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                FrostedButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : FrostedEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
