# Carousel in Nothing OS

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/nothing.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/nothing.md) for the marks alone.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Browse the rooms

```dart
import 'package:nothing_ui/nothing_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = NothingCarouselController();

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
        NothingCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => NothingButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: The number of slides.
- `itemBuilder`: Builds a slide.
- `controller`: Turns the slides from your own buttons.
- `initialPage`: The first slide to show.
- `viewportFraction`: How much of the width one slide takes. Below 1, part of the next slide shows.
- `loop`: Whether the first slide follows the last.
- `autoplayInterval`: The time between automatic turns. Null turns them off. They pause under the pointer, with the focus and under Reduce Motion.
- `onPageChanged`: Called with the index of the new slide.
- `semanticLabel`: The name of the carousel, for a screen reader.
- `showControls`: Whether to show the buttons and dots under the slides.
- `height`: The height of the slides. Null fills the height available, or uses 240 where there is no limit.

API: [NothingCarousel](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
