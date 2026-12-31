# Carousel in Brutalism

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/brutal.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/brutal.md) for the marks alone.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Browse the rooms

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 3.4,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => BrutalButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: The number of pages.
- `itemBuilder`: Builds a page.
- `aspectRatio`: The width of the frame divided by its height.
- `semanticLabel`: The name for a screen reader.
- `onPageChanged`: Called with the index of each new page.
- `controller`: Turns the carousel from outside and says which page is shown, as a `PageController` does for a `PageView`.
- `style`: Its style, over `BrutalThemeData.carouselStyle`.

API: [BrutalCarousel](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
