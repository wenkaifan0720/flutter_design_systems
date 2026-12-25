# Empty state: `FrostedEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`FrostedStatusView`](status-view.md) when something went wrong.
- [`FrostedSkeleton`](skeleton.md) while the content is loading.

## How it is made

`FrostedEmptyState(…)`

- `required Widget title`: The main heading or row label.
- `Widget? body`: Explains why the list is empty.
- `Widget? actionLabel`: The visible label of the available action.
- `Widget? actionIcon`: The act's glyph.
- `VoidCallback? onAction`: Runs when the reader activates the action.
- `Key? actionKey`: A key for the act, where a tap lands: an app's walk names it by it.

Used with it: [`FrostedButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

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
