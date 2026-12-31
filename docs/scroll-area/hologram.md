# Scroll area in Hologram

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hologram.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hologram.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/hologram.md) for rows that keep coming at the end, such as a chat.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Browse the stops

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});

  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 150,
      child: HologramScrollArea(
        controller: scroll,
        child: ListView(
          controller: scroll,
          children: [
            for (var stop = 1; stop <= 12; stop++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Stop $stop'),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The controller of the scroll view in `child`.
- `child`: The scroll view.
- `axis`: The direction it scrolls in.
- `alwaysShown`: Whether the scrollbar is always shown, or only while it scrolls and under the pointer.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `HologramThemeData.scrollAreaStyle`.

API: [HologramScrollArea](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
