# Empty state in Art Deco

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/lacquer.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/lacquer.md) while the content is loading.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Start a reading list

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
                LacquerButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : LacquerStatusView(
              status: LacquerStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                LacquerButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `status`: The state it shows.
- `title`: What it says first.
- `message`: More text under it.
- `icon`: Its icon; null: the state's own.
- `actions`: Buttons under it.

API: [LacquerStatusView](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
