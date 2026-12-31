# Carousel in Liquid Glass

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/liquid_glass.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/liquid_glass.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/liquid_glass.md) for the marks alone.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Browse the rooms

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

void main() => runApp(
  const GlassApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many pictures there are.
- `itemBuilder`: Builds picture `index`; it is cut to `itemSize` with corners of 14.
- `titleBuilder`: Builds the name under picture `index`, on one line; none when null.
- `itemSize`: How big each picture is; on a narrow screen less wide, so that the next one still shows.
- `controller`: Turns it from outside and follows it.
- `onPageChanged`: Called when the page shown changes.
- `semanticLabel`: What a screen reader calls it; "Carousel" in the app's language when null.

API: [GlassCarousel](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
