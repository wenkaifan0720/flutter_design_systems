# Empty state in Sketch

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/sketch.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/sketch.md) while the content is loading.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Start a reading list

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
                SketchButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : SketchStatusView(
              status: SketchStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                SketchButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `status`: What it shows.
- `title`: The title, usually a `Text`.
- `message`: A text below the title, such as the reason or what to do.
- `icon`: The icon; null uses the one of `status`.
- `actions`: Buttons below the text.

API: [SketchStatusView](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
