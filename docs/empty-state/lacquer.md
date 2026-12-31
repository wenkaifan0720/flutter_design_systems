# Empty state in Art Deco

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/lacquer.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/lacquer.md) while the content is loading.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Start a reading list

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
                LacquerButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : LacquerStatusView(
              status: LacquerStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                LacquerButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `status`: What it says, which decides its colour and icon.
- `title`: The title.
- `message`: A text below the title, such as the reason or what to do.
- `icon`: The icon; null uses that of the `status`.
- `actions`: The buttons below the text.

API: [LacquerStatusView](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
