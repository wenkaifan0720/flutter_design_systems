# Carousel: `ExpressiveCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`ExpressiveTabBar`](tabs.md) for sections people go to by name.
- [`ExpressiveScrollArea`](scroll-area.md) for a long list.
- [`ExpressivePageDots`](page-dots.md) for the marks alone.

## How it is made

`ExpressiveCarouselView.multiBrowse(…)`

- `required int itemCount`: How many items there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the content of the item with this index.
- `double? preferredItemWidth`: A large one is about `preferredItemWidth` wide, or half the carousel when null.
- `double? height`: The height; when null, that of the place it is in, or else the width of a large item.
- `double itemSpacing = 0`: The space between two items.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space around the items.
- `ExpressiveCorner itemCorner = ExpressiveCorner.extraLarge`: The corners of the items.
- `ExpressiveCarouselController? controller`: Scrolls it from elsewhere, and tells you the current item.
- `ValueChanged<int>? onItemTap`: Called with the index of a pressed item; null for items that can't be pressed.
- `String? semanticLabel`: The name for a screen reader.
- `double minSmallItemWidth = ExpressiveCarouselBehavior.minSmallItemSize`: The least width of a small item.
- `double maxSmallItemWidth = ExpressiveCarouselBehavior.maxSmallItemSize`: The greatest width of a small item.

`ExpressiveCarouselView.uncontained(…)`: A carousel with items of one size, `itemWidth` wide, or half the carousel when null. Also takes `double? itemWidth`. Without `preferredItemWidth`, `minSmallItemWidth`, `maxSmallItemWidth`.

`ExpressiveCarouselView.hero(…)`: A carousel with one large item between two small ones. Also takes `double? maxItemWidth`. Without `preferredItemWidth`.

`ExpressiveCarouselView.fullScreen(…)`: A carousel with one item at a time over its whole size, which scrolls up and down. Without `preferredItemWidth`, `height`, `padding`, `minSmallItemWidth`, `maxSmallItemWidth`.

## Its pieces

`ExpressiveCarouselController(…)`: Scrolls an `ExpressiveCarouselView` and tells you its current item.

- `int initialItem = 0`: The index of the item at first.

`ExpressiveCorner`: `none`, `extraSmall`, `small`, `medium`, `large`, `largeIncreased`, `extraLarge`, `extraLargeIncreased`, `extraExtraLarge`, `full`

Used with it: [`ExpressiveFilledButton`](button.md), [`ExpressiveOutlinedButton`](buttons.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});
  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  final pages = ExpressiveCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, room) => ExpressiveCarouselView.uncontained(
            controller: pages,
            height: 90,
            itemWidth: room.maxWidth,
            itemCount: rooms.length,
            semanticLabel: 'Rooms',
            itemBuilder: (context, i) => Center(child: Text(rooms[i])),
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Wrap(
            spacing: 8,
            children: [
              ExpressiveOutlinedButton(
                onPressed: pages.currentItem > 0
                    ? () => pages.animateToItem(pages.currentItem - 1)
                    : null,
                child: Text('Previous'),
              ),
              ExpressiveFilledButton(
                onPressed: pages.currentItem < rooms.length - 1
                    ? () => pages.animateToItem(pages.currentItem + 1)
                    : null,
                child: Text('Next'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
```
