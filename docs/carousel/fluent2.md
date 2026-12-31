# Carousel in Fluent

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/fluent2.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/fluent2.md) for the marks alone.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Browse the rooms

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `children`: The slides.
- `semanticLabel`: The name for a screen reader.
- `initialItem`: The index of the first slide shown.
- `looping`: Whether the first slide follows the last.
- `autoplay`: The time until the next slide comes by itself, with a button to pause; null doesn't move by itself.
- `onChanged`: Called with the index of the new slide.
- `controller`: Shows another slide from your code, and tells which one is shown.
- `aspect`: The width of a slide divided by its height.

API: [Fluent2CarouselView](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2CarouselView-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the slides are one Tab stop: the arrow keys turn them, Home and End go to the first and the last. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
