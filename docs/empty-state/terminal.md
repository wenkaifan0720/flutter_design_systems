# Empty state in Terminal

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/terminal.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/terminal.md) while the content is loading.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Start a reading list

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

void main() => runApp(
  const TermApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The main heading or row label.
- `message`: Explains why the list is empty.
- `glyph`: Adds an icon to the empty state.
- `action`: Supplies the action for the empty state.

API: [TermEmptyState](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
