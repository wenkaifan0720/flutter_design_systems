# Empty state in Windows 95

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/windows_95.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/windows_95.md) while the content is loading.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Start a reading list

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
                Win95Button(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : Win95StatusView(
              picture: const Win95Picture(Win95Pictures.inbox),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                Win95Button(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `picture`: The picture above the title, usually a `Win95Picture`, which is twice as large here with a finger; null for none.
- `title`: What happened, in short.
- `message`: More text below the title.
- `actions`: The buttons, one below the other, the main one first.

API: [Win95StatusView](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95StatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
