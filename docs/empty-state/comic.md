# Empty state in Comic

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/comic.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/comic.md) while the content is loading.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Start a reading list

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

void main() => runApp(
  const ComicApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The primary heading.
- `body`: The main content of the page or section.
- `art`: A ComicMark or a ComicThought, for what is missing.
- `action`: The optional action beside this content.

API: [ComicEmptyState](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
