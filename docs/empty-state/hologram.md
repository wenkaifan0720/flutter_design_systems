# Empty state in Hologram

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hologram.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hologram.md) while the content is loading.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Start a reading list

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                HologramButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HologramStatusView(
              icon: const Icon(LucideIcons.bookOpen),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HologramButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What happened, as a short title.
- `message`: What the user can do.
- `icon`: The icon; null uses that of `tone`, or none without one.
- `tone`: The status whose colour the ring and the icon have; null uses the accent colour.
- `actions`: Buttons below the text.
- `compact`: Whether it is smaller, for a card or a list.

API: [HologramStatusView](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action is a Tab stop.
- **Screen readers.** The heading is read before the text and the action. Say in it what is missing, such as "No books yet".
- **Direction and type.** The words follow the reading direction and wrap.
