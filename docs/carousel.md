# Carousel

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections people go to by name.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area.md) for a long list.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots.md) for the marks alone.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/cupertino.md).

## Browse the rooms

```dart
import 'package:appliance_ui/appliance_ui.dart';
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
        ApplianceCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => ApplianceButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: BrowseRooms()),
  ),
);
```

## Parameters

- `itemCount`: How many slides.
- `itemBuilder`: Builds a slide.
- `height`: The window's height.
- `loop`: Whether the last slide turns to the first.
- `onPageChanged`: Called with the slide turned to.
- `controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `semanticLabel`: Its name for a screen reader.
- `style`: Overrides the component’s themed appearance for this instance.

API: [ApplianceCarousel](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCarousel-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the carousel or its controls. Try its arrow keys or navigation buttons to move to the adjacent room.
- **Screen readers.** Read the room name and the position information the look provides as you move between slides.
- **Direction and type.** Check the direction of travel in RTL. Try a phone’s width at 200% text and read the room on each slide.
