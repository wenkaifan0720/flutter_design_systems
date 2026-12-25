# Empty state in Retro Desktop

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/retro_desktop.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/retro_desktop.md) while the content is loading.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Start a reading list

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: added
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('A Field Guide'),
                  const SizedBox(height: 12),
                  RetroDesktopButton(
                    Text('Remove book'),
                    onPressed: () => setState(() => added = false),
                  ),
                ],
              )
            : RetroDesktopEmptyState(
                title: Text('No books yet'),
                message: Text('Books you save will appear here.'),
                action: RetroDesktopButton(
                  Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: The heading displayed above the content.
- `message`: The message displayed to the user.
- `art`: Optional caller-supplied illustration or decoration.
- `action`: An optional action shown beside the content.

API: [RetroDesktopEmptyState](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
