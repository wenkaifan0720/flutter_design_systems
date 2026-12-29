# Empty state in Liquid Glass

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/liquid_glass.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/liquid_glass.md) while the content is loading.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Start a reading list

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
                GlassButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : GlassEmptyState(
              icon: const Icon(CupertinoIcons.book),
              title: const Text('No books yet'),
              description: const Text('Books you save will appear here.'),
              actions: [
                GlassEmptyStateAction(
                  label: 'Add book',
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `icon`: A picture over the title, drawn 48 points large in grey: an `Icon`, mostly.
- `title`: What is missing, in bold.
- `description`: More about it, or what to do, in grey.
- `actions`: What can be done about it, under the words, one under the other: `GlassEmptyStateAction`s, mostly.
- `GlassEmptyStateAction`: An action under the words: its label and what a press does.

API: [GlassEmptyState](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
