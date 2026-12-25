# Empty state in Cyberdeck

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/cyberdeck.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cyberdeck.md) while the content is loading.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Start a reading list

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
                CyberdeckButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : CyberdeckEmptyState(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              action: CyberdeckButton(
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: Short heading.
- `message`: Supporting explanation.
- `icon`: Schematic icon above the title.
- `action`: Optional call-to-action button.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckEmptyState](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
