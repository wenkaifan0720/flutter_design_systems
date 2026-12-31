# Carousel: `GlassCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`GlassSegmentedControl`](tabs.md) for sections people go to by name.
- [`GlassPageDots`](page-dots.md) for the marks alone.

## How it is made

`GlassCarousel(…)`

- `required int itemCount`: How many pictures there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds picture `index`; it is cut to `itemSize` with corners of 14.
- `IndexedWidgetBuilder? titleBuilder`: Builds the name under picture `index`, on one line; none when null.
- `Size itemSize = const Size(200, 120)`: How big each picture is; on a narrow screen less wide, so that the next one still shows.
- `RawCarouselController? controller`: Turns it from outside and follows it.
- `ValueChanged<int>? onPageChanged`: Called when the page shown changes.
- `String? semanticLabel`: What a screen reader calls it; "Carousel" in the app's language when null.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `itemCount >= 0`.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`GlassButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  static const colours = [
    Color(0xFF8E9AAF),
    Color(0xFFCBC0D3),
    Color(0xFFDEE2FF),
  ];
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
        GlassCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          itemSize: const Size(260, 120),
          itemCount: rooms.length,
          itemBuilder: (context, i) => ColoredBox(color: colours[i]),
          titleBuilder: (context, i) => Text(rooms[i]),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => GlassButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
