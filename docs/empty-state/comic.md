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

- `title`: What is missing, such as "No plans yet".
- `body`: More text under the title, such as how something gets here.
- `art`: Something above the title, such as an icon or a `ComicThought`.
- `action`: A button below, as to add the first item.

API: [ComicEmptyState](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
