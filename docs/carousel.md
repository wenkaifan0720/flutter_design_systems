# Carousel

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots.md) for the marks alone.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/cupertino.md).

## Browse the rooms

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = AntCarouselController();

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
        AntCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => ColoredBox(
            color: const Color(0xFF364D79),
            child: Center(
              child: Text(
                rooms[i],
                style: const TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => AntButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many slides there are.
- `itemBuilder`: A slide.
- `controller`: Turns it from outside.
- `initialPage`: The slide it opens on.
- `viewportFraction`: How much of the width a slide takes; under 1 its neighbours show beside it.
- `loop`: Whether the last slide leads on to the first.
- `autoplayInterval`: How often it turns by itself; never when null. It waits while a pointer or the keyboard is on it, and when the reader asked for less motion.
- `onPageChanged`: Called with the slide it turns to.
- `showIndicator`: Whether the short lines stand at its foot.
- `showArrows`: Whether arrows stand at its sides, for a pointer.
- `height`: How tall a slide is. When null it fills the height it is given, or takes 220 where that has no end.
- `semanticLabel`: What a screen reader calls it.

API: [AntCarousel](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** The slides are one Tab stop: the arrow keys turn them, Home and End go to the ends. Buttons and dots, where a design system shows them, are stops of their own.
- **Screen readers.** Each slide is read with its place, such as "Slide 2 of 5". Give every slide something to read: a picture needs a description.
- **Motion.** Slides that turn by themselves wait under a pointer or the keyboard, and stand still with Reduce Motion.
- **Direction and type.** In right-to-left text the next slide comes from the left.
