# Carousel in Minimal

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/minimal.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/minimal.md) for the marks alone.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Browse the rooms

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `children`: The slides, in order.
- `height`: The slides' height.
- `viewportFraction`: Each slide's share of the width.
- `loop`: Whether the last slide turns on to the first, and back.
- `autoplay`: Sets the interval between automatic advances.
- `initialPage`: The slide it starts on.
- `onPageChanged`: Called when the slide shown changes.
- `controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `semanticLabel`: What a screen reader calls it.
- `showControls`: Whether the arrows, dots and pause show under the slides.
- `focusNode`: The carousel's keyboard stop (the arrow keys turn the slides).
- `autofocus`: Whether it takes focus when it first shows.

API: [MinimalCarouselView](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCarouselView-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
