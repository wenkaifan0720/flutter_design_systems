# Carousel: `LedgerCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`LedgerTabs`](tabs.md) for sections people go to by name.
- [`LedgerScrollArea`](scroll-area.md) for a long list.
- [`LedgerPageDots`](page-dots.md) for the marks alone.

## How it is made

`LedgerCarousel(…)`

- `required int itemCount`: How many slides there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the slide at an index.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 180`: The height of a slide at the normal text size.
- `double viewportFraction = 1`: How much of the width a slide takes; below 1, the next ones can be seen.
- `RawCarouselController? controller`: Turns the slides from your code, and tells which one is shown; null creates one.
- `ValueChanged<int>? onPageChanged`: Called when another slide is shown.

Has to be true: `itemCount >= 0`; `height > 0`; `viewportFraction > 0 && viewportFraction <= 1`.

## Its pieces

`RawCarouselController(…)`: Changes the slide of a `RawCarousel` from outside, and tells which one shows.

- `int initialPage = 0`: The slide shown first.

Has to be true: `initialPage >= 0`.

Used with it: [`LedgerButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => LedgerButton(
            Text('Back to the ${rooms.first}'),
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
          ),
        ),
      ],
    ),
  );
}
```
