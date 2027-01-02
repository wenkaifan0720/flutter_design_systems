# Scroll area

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end.md) for rows that keep coming at the end, such as a chat.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/cupertino.md).

## Browse the stops

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});

  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 150,
      child: AntScrollArea(
        controller: scroll,
        semanticLabel: 'Route stops',
        child: ListView(
          controller: scroll,
          children: [
            for (var stop = 1; stop <= 12; stop++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Stop $stop'),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The controller of `child`.
- `child`: The scroll view.
- `axis`: Whether it scrolls up and down or sideways.
- `alwaysShown`: Whether the bar is always shown, not only while it scrolls.
- `focusable`: Whether it can get the keyboard's focus.
- `semanticLabel`: The name for a screen reader.

API: [AntScrollArea](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
