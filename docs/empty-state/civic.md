# Empty state in Civic

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/civic.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md) while the content is loading.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Start a reading list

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

void main() => runApp(
  const CivicApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What there is not, in a sentence.
- `children`: What it means and what to try, a paragraph apart.
- `actions`: Supplies the actions in reading order.
- `announce`: Whether a screen reader hears title as it appears.
- `isPageHeading`: Treats the empty-state title as the page heading.

API: [CivicEmptyState](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
