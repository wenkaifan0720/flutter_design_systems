# Carousel in Streamline

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/streamline.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/streamline.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/streamline.md) for the marks alone.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Browse the rooms

```dart
import 'package:streamline_ui/streamline_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = StreamlineCarouselController();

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
        StreamlineCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => StreamlineButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: The number of slides.
- `itemBuilder`: Builds a slide.
- `controller`: Turns the slides from outside.
- `initialPage`: The index of the first slide shown.
- `viewportFraction`: How much of the width a slide takes.
- `loop`: Whether the first slide follows the last.
- `autoplayInterval`: How often it turns by itself; null never does.
- `onPageChanged`: Called with the index of the new slide.
- `semanticLabel`: The name for a screen reader.
- `showControls`: Whether the buttons and dots below it show.
- `height`: The height of the slides; null takes the available height, or 240 where that is unlimited.

API: [StreamlineCarousel](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
