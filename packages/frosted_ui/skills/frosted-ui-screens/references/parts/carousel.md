# Carousel: `FrostedCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`FrostedTabBar`](tabs.md) for sections people go to by name.
- [`FrostedScrollArea`](scroll-area.md) for a long list.
- [`FrostedPageDots`](page-dots.md) for the marks alone.

## How it is made

`FrostedCarouselView(…)`

- `required List<Widget> children`: The child widgets in reading order.
- `double height = 200`: The vertical space reserved for the component.
- `double viewportFraction = 1`: Sets the share of the viewport used by one slide.
- `bool loop = false`: Allows the sequence to wrap around.
- `Duration? autoplay`: How often it turns by itself; null never.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onPageChanged`: Receives the index of the new slide.
- `String? semanticLabel`: The label exposed to a screen reader.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool stepsBesideDots = false`: Whether previous and next stand either side of the dots under the slides rather than over the slides' sides: for slides that are what is looked at (a picture in a viewer), which a key over them would cover.

`FrostedCarouselView.builder(…)`: A carousel of `itemCount` slides from `itemBuilder`. Also takes `required int itemCount`, `required IndexedWidgetBuilder itemBuilder`. Without `children`.

Used with it: [`FrostedButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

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
