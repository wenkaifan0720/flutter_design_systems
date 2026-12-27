# Empty state in Frosted Glass

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/frosted.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/frosted.md) while the content is loading.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Start a reading list

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
                FrostedButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : FrostedEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The main heading or row label.
- `body`: Explains why the list is empty.
- `actionLabel`: The visible label of the available action.
- `onAction`: Runs when the reader activates the action.

API: [FrostedEmptyState](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
