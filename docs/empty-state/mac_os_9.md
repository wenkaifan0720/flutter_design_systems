# Empty state in Mac OS 9

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/mac_os_9.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/mac_os_9.md) while the content is loading.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Start a reading list

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
                MacOs9Button(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : MacOs9StatusView(
              picture: const MacOs9Icon(MacOs9Icons.inbox),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                MacOs9Button(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `picture`: The picture above the title, of any size; null for none.
- `title`: What happened, in short.
- `message`: More text below the title.
- `actions`: The buttons, one below the other, the main one first.

API: [MacOs9StatusView](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9StatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
