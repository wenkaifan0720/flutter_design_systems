# Empty state: `ComicEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`ComicStatusView`](status-view.md) when something went wrong.
- [`ComicSkeleton`](skeleton.md) while the content is loading.

## How it is made

`ComicEmptyState(…)`

- `required Widget title`: What is missing, such as "No plans yet".
- `Widget? body`: More text under the title, such as how something gets here.
- `Widget? art`: Something above the title, such as an icon or a `ComicThought`.
- `Widget? action`: A button below, as to add the first item.

Used with it: [`ComicButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:comic_ui/comic_ui.dart';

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
                ComicButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ComicEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              action: ComicButton(
                child: Text('Add book'),
                onPressed: () => setState(() => added = true),
              ),
            ),
    ),
  );
}
```
