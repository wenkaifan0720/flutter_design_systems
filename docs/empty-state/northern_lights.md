# Empty state in Northern Lights

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/northern_lights.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/northern_lights.md) while the content is loading.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Start a reading list

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
                AuroraButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : AuroraStatusView(
              icon: const AuroraIcon(AuroraIcons.folder),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                AuroraButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, in a short sentence.
- `message`: More text below the title.
- `icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `actions`: The buttons, the main one first.
- `compact`: Whether it is smaller, for a card or a list.

API: [AuroraStatusView](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
