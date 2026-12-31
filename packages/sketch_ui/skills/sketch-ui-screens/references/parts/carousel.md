# Carousel: `SketchCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`SketchTabBar`](tabs.md) for sections people go to by name.
- [`SketchScrollArea`](scroll-area.md) for a long list.
- [`SketchPageDots`](page-dots.md) for the marks alone.

## How it is made

`SketchCarousel(…)`

- `required int itemCount`: How many slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `double aspectRatio = 16 / 9`: The width of a slide divided by its height.
- `String? semanticLabel`: The name for a screen reader; null says "Carousel" in the user's language.
- `RawCarouselController? controller`: Moves the carousel from outside, as a `PageController` does with a `PageView`, and tells which slide is shown.
- `ValueChanged<int>? onPageChanged`: Called with the index of the slide that comes into view.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`SketchButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
```
