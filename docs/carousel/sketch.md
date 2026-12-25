# Carousel in Sketch

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/sketch.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/sketch.md) for the marks alone.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Browse the rooms

```dart
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});
  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = RawCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        SketchCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 3.4,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => SketchButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many slides.
- `itemBuilder`: Builds slide i.
- `aspectRatio`: The slides' width over their height.
- `semanticLabel`: What a screen reader calls it; null: the app's word for a carousel.
- `onPageChanged`: Called as a slide comes to rest.
- `controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.

API: [SketchCarousel](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the carousel or its controls. Try its arrow keys or navigation buttons to move to the adjacent room.
- **Screen readers.** Read the room name and the position information the look provides as you move between slides.
- **Direction and type.** Check the direction of travel in RTL. Try a phone’s width at 200% text and read the room on each slide.
