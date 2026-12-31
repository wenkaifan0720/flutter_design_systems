# Empty state: `Fluent2EmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`Fluent2StatusView`](status-view.md) when something went wrong.
- [`Fluent2Skeleton`](skeleton.md) while the content is loading.

## How it is made

`Fluent2EmptyState(…)`

- `required Widget title`: What is empty, in one line.
- `Widget? body`: What the user can do about it.
- `Widget icon = const Fluent2Icon(Fluent2Icons.documentText)`: The icon above the title.
- `Widget? actionLabel`: The label of the button; null shows none.
- `Widget? actionIcon`: The icon of the button.
- `VoidCallback? onAction`: Called when the button is pressed; null disables it.
- `Key? actionKey`: The key of the button, as for a test.

Used with it: [`Fluent2Button`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
                Fluent2Button(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : Fluent2EmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
