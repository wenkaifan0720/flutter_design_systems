# Carousel: `MinimalCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`MinimalTabBar`](tabs.md) for sections people go to by name.
- [`MinimalScrollArea`](scroll-area.md) for a long list.
- [`MinimalPageDots`](page-dots.md) for the marks alone.

## How it is made

`MinimalCarouselView(…)`

- `required List<Widget> children`: The slides.
- `double? height`: The height of the slides; null uses the style's size, or 200.
- `double viewportFraction = 1`: Each slide's share of the width.
- `bool loop = false`: Whether the first slide follows the last one.
- `Duration? autoplay`: How long each slide shows before the next one; null doesn't turn by itself.
- `int initialPage = 0`: The index of the first slide.
- `RawCarouselController? controller`: Turns the slides from elsewhere, as a `PageController` does for a `PageView`.
- `ValueChanged<int>? onPageChanged`: Called with the index of the slide that shows.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether it has buttons and dots under the slides.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalCarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => MinimalButton(
            variant: MinimalButtonVariant.secondary,
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
