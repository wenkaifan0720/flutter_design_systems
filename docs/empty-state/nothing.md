# Empty state in Nothing OS

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/nothing.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/nothing.md) while the content is loading.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Start a reading list

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
                NothingButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : NothingStatusView(
              icon: NothingIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                NothingButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in a few words.
- `message`: What to do next.
- `icon`: The icon above the title. By default it follows the tone.
- `actions`: Buttons under the message.
- `compact`: Whether to use a smaller icon and title, for a small panel.
- `picture`: A picture in place of the icon, in a frame of dots.
- `tone`: The kind of message: neutral, success, warning or danger. It sets the icon and its colour.

API: [NothingStatusView](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
