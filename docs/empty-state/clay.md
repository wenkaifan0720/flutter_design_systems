# Empty state in Claymorphism

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/clay.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/clay.md) while the content is loading.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Start a reading list

```dart
import 'package:clay_ui/clay_ui.dart';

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
                ClayButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ClayStateView(
              state: ClayState.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                ClayButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `state`: The state.
- `title`: The title.
- `message`: More about it.
- `icon`: The icon; null uses the one of `state`.
- `actions`: Buttons to go on.

API: [ClayStateView](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayStateView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
