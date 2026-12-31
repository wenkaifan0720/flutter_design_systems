# Empty state: `TermEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`TermStatusView`](status-view.md) when something went wrong.
- [`TermSkeleton`](skeleton.md) while the content is loading.

## How it is made

`TermEmptyState(…)`

- `required Widget title`: What is empty.
- `Widget? message`: What one can do about it.
- `Widget glyph = const Text('∅')`: The icon before the title.
- `Widget? action`: A button below the text.

Used with it: [`TermButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
                TermButton(
                  label: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : TermEmptyState(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              action: TermButton(
                label: Text('Add book'),
                onPressed: () => setState(() => added = true),
              ),
            ),
    ),
  );
}
```
