# Empty state in Gloss

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/gloss.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/gloss.md) while the content is loading.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Start a reading list

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
                GlossButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : GlossStateView(
              state: GlossState.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                GlossButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `state`: The state.
- `title`: What it means.
- `message`: More about it.
- `icon`: Supplies the component’s icon.
- `actions`: Supplies the actions in reading order.

API: [GlossStateView](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossStateView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
