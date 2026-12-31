# Empty state: `ExpressiveEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`ExpressiveStatusView`](status-view.md) when something went wrong.
- [`ExpressiveSkeleton`](skeleton.md) while the content is loading.

## How it is made

`ExpressiveEmptyState(…)`

- `required Widget icon`: The icon.
- `required Widget title`: What is missing, such as "No habits yet".
- `Widget? body`: What to do about it; null for none.
- `Widget? actionLabel`: The label of the button; null shows no button.
- `VoidCallback? onAction`: Called by the button; null disables it.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
                ExpressiveOutlinedButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ExpressiveEmptyState(
              icon: Icon(ExpressiveSymbols.inbox),
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
