# Empty state: `CivicEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`CivicSkeleton`](skeleton.md) while the content is loading.

## How it is made

`CivicEmptyState(…)`

- `required Widget title`: The message, in a sentence.
- `List<Widget> children = const []`: What it means and what to try.
- `List<Widget> actions = const []`: Buttons and links for what the user can do.
- `bool announce = false`: Whether a screen reader says `title` when it appears, such as when a search finds nothing.
- `bool isPageHeading = false`: Whether `title` is the heading of the page.

Used with it: [`CivicButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:civic_ui/civic_ui.dart';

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
                CivicButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : CivicEmptyState(
              title: Text('No books yet'),
              actions: [
                CivicButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
              children: [const Text('Books you save will appear here.')],
            ),
    ),
  );
}
```
