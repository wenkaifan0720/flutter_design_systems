# Carousel: `FrostedCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`FrostedTabBar`](tabs.md) for sections people go to by name.
- [`FrostedScrollArea`](scroll-area.md) for a long list.
- [`FrostedPageDots`](page-dots.md) for the marks alone.

## How it is made

`FrostedCarouselView(…)`

- `required List<Widget> children`: The slides; null in `FrostedCarouselView.builder`.
- `double height = 200`: The height of the slides.
- `double viewportFraction = 1`: How much of the width a slide has.
- `bool loop = false`: Whether the first slide follows the last.
- `Duration? autoplay`: How long each slide shows before the next; null stays.
- `RawCarouselController? controller`: Moves the carousel from outside, as a `PageController` a `PageView`, for buttons of your own (`RawCarouselController.nextPage`, `RawCarouselController.animateToPage`).
- `ValueChanged<int>? onPageChanged`: Called with the index of the new slide.
- `String? semanticLabel`: Its name for a screen reader; null uses `RawWidgetsLocalizations.carouselLabel`, "Carousel".
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `bool stepsBesideDots = false`: Whether the buttons for the slide before and the next are beside the dots, and not over the slides, as for pictures that they would cover.

`FrostedCarouselView.builder(…)`: A carousel of `itemCount` slides from `itemBuilder`. Also takes `required int itemCount`, `required IndexedWidgetBuilder itemBuilder`. Without `children`.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`FrostedButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedCarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => FrostedButton.glass(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
