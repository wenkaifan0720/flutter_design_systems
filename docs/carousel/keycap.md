# Carousel in Keycap

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/keycap.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/keycap.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/keycap.md) for the marks alone.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Browse the rooms

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => KeycapButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many slides.
- `itemBuilder`: Builds a slide.
- `semanticLabel`: The name for a screen reader.
- `onPageChanged`: Called with the index of the slide that comes into view.
- `controller`: Moves the carousel from outside, as a `PageController` does with a `PageView`, and tells which slide is shown.
- `height`: The height.

API: [KeycapCarousel](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
