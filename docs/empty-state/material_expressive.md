# Empty state in Material 3 Expressive

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/material_expressive.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material_expressive.md) while the content is loading.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Start a reading list

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
                ExpressiveOutlinedButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ExpressiveEmptyState(
              icon: Icon(ExpressiveSymbols.inbox),
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `icon`: The icon (one of ExpressiveSymbols).
- `title`: What is missing.
- `body`: Supplies the explanation beneath the heading.
- `actionLabel`: Sets the text of the empty state’s action.
- `onAction`: What the call to action does.
- `style`: Stateful visual overrides for the screen-state panel.

API: [ExpressiveEmptyState](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
