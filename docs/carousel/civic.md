# Carousel in Civic

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/civic.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/civic.md) for the marks alone.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Browse the rooms

The Previous and Next buttons under the slides move one at a time, so no one has to drag.

```dart
import 'package:civic_ui/civic_ui.dart';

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
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CivicCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 96,
          itemCount: rooms.length,
          itemBuilder: (context, index) => ColoredBox(
            color: context.civicTheme.surface,
            child: Center(
              child: Text(rooms[index], style: context.civicText.headingM),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Text(
                'Room ${pages.page + 1} of ${rooms.length}: ${rooms[pages.page]}',
              ),
              CivicButton.secondary(
                expand: false,
                onPressed: pages.page == 0
                    ? null
                    : () => pages.animateToPage(0),
                child: Text('Back to the ${rooms.first}'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: The number of pages.
- `itemBuilder`: Builds a page.
- `semanticLabel`: The name for a screen reader, such as "Photos of Zone B".
- `height`: The height of the pages.
- `onPageChanged`: Called with the index of the page when it changes.
- `controller`: Turns the pages from outside and has the current page; null creates one.
- `previousLabel`: The label of the button back; "Previous" in the app's language when null.
- `nextLabel`: The label of the button forward; "Next" in the app's language when null.

API: [CivicCarousel](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
