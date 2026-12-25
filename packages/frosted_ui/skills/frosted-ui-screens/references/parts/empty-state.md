# Empty state: `FrostedEmptyState`

An empty state explains what belongs in a collection before its first item appears. When there is a natural first step, put that action beside the explanation.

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
