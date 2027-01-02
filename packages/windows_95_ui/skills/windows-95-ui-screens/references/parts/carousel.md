# Carousel: `Win95CarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`Win95Tabs`](tabs.md) for sections people go to by name.
- [`Win95ScrollArea`](scroll-area.md) for a long list.
- [`Win95PageDots`](page-dots.md) for the marks alone.

## How it is made

`Win95CarouselView(…)`

- `required List<Widget> children`: The pages.
- `double? height`: The height of a page.
- `double viewportFraction = 1`: How much of the frame a page fills.
- `bool loop = false`: Whether the first page follows the last.
- `Duration? autoplay`: The time after which the next page comes by itself.
- `int initialPage = 0`: The page that shows first.
- `ValueChanged<int>? onPageChanged`: Called with the page that shows.
- `Win95CarouselController? controller`: Turns the pages from elsewhere.
- `String? semanticLabel`: What a screen reader calls it.
- `bool showControls = true`: Whether there are arrows and dots below.
- `FocusNode? focusNode`: The focus of the pages.
- `bool autofocus = false`: Whether the pages take the focus when they appear.

Used with it: [`Win95Button`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = Win95CarouselController();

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
        Win95CarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Win95Button(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
