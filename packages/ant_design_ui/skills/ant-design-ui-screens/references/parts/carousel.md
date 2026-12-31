# Carousel: `AntCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`AntTabs`](tabs.md) for sections people go to by name.
- [`AntScrollArea`](scroll-area.md) for a long list.
- [`AntPageIndicator`](page-dots.md) for the marks alone.

## How it is made

`AntCarousel(…)`

- `required int itemCount`: The number of pages.
- `required IndexedWidgetBuilder itemBuilder`: Builds a page.
- `AntCarouselController? controller`: Turns the pages from outside; null creates one.
- `int initialPage = 0`: The index of the page shown at first.
- `double viewportFraction = 1`: The width of a page, as a fraction of the carousel; below 1 the next pages are partly visible.
- `bool loop = false`: Whether the first page follows the last.
- `Duration? autoplayInterval`: The time after which it turns by itself; null for never.
- `ValueChanged<int>? onPageChanged`: Called with the index of the page when it changes.
- `String? semanticLabel`: The name for a screen reader.
- `bool showIndicator = true`: Whether a line for each page is shown at the bottom.
- `bool showArrows = false`: Whether arrows are shown at the sides, on a desktop.
- `double? height`: The height of a page; when null, the available height, or 220 where that has no limit.

Used with it: [`AntButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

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
```
