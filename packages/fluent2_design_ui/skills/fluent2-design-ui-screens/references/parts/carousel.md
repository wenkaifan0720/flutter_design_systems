# Carousel: `Fluent2CarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`Fluent2TabList`](tabs.md) for sections people go to by name.
- [`Fluent2ScrollArea`](scroll-area.md) for a long list.
- [`Fluent2PageDots`](page-dots.md) for the marks alone.

## How it is made

`Fluent2CarouselView(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required List<Widget> children`: The slides.
- `String? semanticLabel`: The name for a screen reader.
- `int initialItem = 0`: The index of the first slide shown.
- `bool looping = false`: Whether the first slide follows the last.
- `Duration? autoplay`: The time until the next slide comes by itself, with a button to pause; null doesn't move by itself.
- `RawCarouselController? controller`: Shows another slide from your code, and tells which one is shown.
- `ValueChanged<int>? onChanged`: Called with the index of the new slide.
- `double aspect = 16 / 9`: The width of a slide divided by its height.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`Fluent2Button`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2CarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          aspect: 3.4,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Fluent2Button(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
