# Scroll area in Pixel

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/pixel_art.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/pixel_art.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/pixel_art.md) for rows that keep coming at the end, such as a chat.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Browse the stops

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      child: PixelScrollArea(
        controller: scroll,
        semanticLabel: 'Route stops',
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
  const PixelApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The scroll view's controller.
- `child`: The scroll view.
- `axis`: Which way it scrolls.
- `alwaysShown`: Whether the bar shows while nothing scrolls.
- `semanticLabel`: Its name, for a screen reader.

API: [PixelScrollArea](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
