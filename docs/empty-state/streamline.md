# Empty state in Streamline

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/streamline.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/streamline.md) while the content is loading.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Start a reading list

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
                StreamlineButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : StreamlineStatusView(
              icon: const StreamlineIcon(StreamlineIcons.book),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                StreamlineButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in short.
- `message`: More about it, and what to do.
- `icon`: The icon; null uses the one of `tone`, or none without a `tone`.
- `actions`: Buttons below the text.
- `compact`: Whether it is smaller, for a card or a list.

API: [StreamlineStatusView](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
