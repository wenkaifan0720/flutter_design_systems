# Carousel in Material 3 Expressive

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material_expressive.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material_expressive.md) for the marks alone.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Browse the rooms

Use the Previous and Next buttons to move the ExpressiveCarouselController by one slide.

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

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many items there are.
- `itemBuilder`: Builds item index's content, laid out at the focal size and masked.
- `height`: Sets the height of the media frame.
- `itemSpacing`: The gap between items.
- `padding`: Insets before the first and after the last item (main axis), and above and below the items (cross axis).
- `itemCorner`: The corner every item's mask is rounded by.
- `controller`: Drives the carousel and reports its current item.
- `onItemTap`: Receives the index of the tapped slide.
- `style`: Overrides the component’s themed appearance for this instance.
- `semanticLabel`: What a screen reader calls the carousel.
- `minSmallItemWidth`: The smallest a small item may be (Compose's MinSmallItemSize).
- `maxSmallItemWidth`: The largest a small item may be (Compose's MaxSmallItemSize).

API: [ExpressiveCarouselView](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveCarouselView-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
