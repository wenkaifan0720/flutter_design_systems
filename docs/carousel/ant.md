# Carousel in Ant Design

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ant.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/ant.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/ant.md) for the marks alone.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Browse the rooms

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = AntCarouselController();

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
        AntCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => ColoredBox(
            color: const Color(0xFF364D79),
            child: Center(
              child: Text(
                rooms[i],
                style: const TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => AntButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: The number of pages.
- `itemBuilder`: Builds a page.
- `controller`: Turns the pages from outside; null creates one.
- `initialPage`: The index of the page shown at first.
- `viewportFraction`: The width of a page, as a fraction of the carousel; below 1 the next pages are partly visible.
- `loop`: Whether the first page follows the last.
- `autoplayInterval`: The time after which it turns by itself; null for never.
- `onPageChanged`: Called with the index of the page when it changes.
- `showIndicator`: Whether a line for each page is shown at the bottom.
- `showArrows`: Whether arrows are shown at the sides, on a desktop.
- `height`: The height of a page; when null, the available height, or 220 where that has no limit.
- `semanticLabel`: The name for a screen reader.

API: [AntCarousel](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
