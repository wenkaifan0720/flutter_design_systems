# Carousel in Hologram

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hologram.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hologram.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/hologram.md) for the marks alone.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Browse the rooms

With the frame focused, Left and Right turn it a slide (mirrored right to left), Home and End go to the first and last.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = HologramCarouselController();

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
        HologramCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 3,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => HologramButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many slides.
- `itemBuilder`: Builds a slide.
- `controller`: Turns it from outside: a `HologramCarouselController`.
- `initialPage`: The slide it starts on.
- `aspectRatio`: The frame's width over its height.
- `loop`: Whether the last slide turns on to the first.
- `autoplayInterval`: How long each slide stays when it plays by itself; null: it does not.
- `onPageChanged`: Called with the slide shown.
- `semanticLabel`: What a screen reader calls it.
- `showControls`: Whether the keys and pips show under the frame.
- `playLabel`: What a screen reader calls the key that plays it.
- `pauseLabel`: What a screen reader calls the key that pauses it.
- `style`: Overrides, over `HologramThemeData.carouselStyle`: the frame's light (`sideColor`) and corners (`borderRadius`).

API: [HologramCarousel](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
