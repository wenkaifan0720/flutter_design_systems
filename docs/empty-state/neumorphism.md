# Empty state in Neumorphism

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/neumorphism.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/neumorphism.md) while the content is loading.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Start a reading list

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
                NeumorphicButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeumorphicEmptyState(
                  title: Text('No books yet'),
                  body: Text('Books you save will appear here.'),
                ),
                const SizedBox(height: 12),
                NeumorphicButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `style`: The style; it overrides `NeumorphicThemeData.cardStyle`.
- `title`: The title.
- `body`: More text below the title, such as how something gets here.
- `icon`: An icon for what is empty; null shows a plain mark.

API: [NeumorphicEmptyState](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
