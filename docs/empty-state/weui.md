# Empty state in WeUI

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/weui.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/weui.md) while the content is loading.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Start a reading list

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
                WeButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : WeStatusView(
              icon: WeIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                WeButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in a few words. A screen reader hears it as a heading.
- `message`: More about it.
- `icon`: The icon over it; the `tone`'s own when null, none for a neutral one.
- `actions`: What can be done, the main one first.
- `compact`: Whether it stands in a small place: a card, a list.
- `picture`: A picture in place of the icon.
- `tone`: What it says has happened.

API: [WeStatusView](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
