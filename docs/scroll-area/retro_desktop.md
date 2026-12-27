# Scroll area in Retro Desktop

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/retro_desktop.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/retro_desktop.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/retro_desktop.md) for rows that keep coming at the end, such as a chat.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Browse the stops

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SizedBox(
        height: 150,
        child: RetroDesktopScrollArea(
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
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: Controls the scroll position. Give the child scroll view the same controller.
- `child`: The scroll view, on controller.
- `axis`: Which way it scrolls.
- `semanticLabel`: Its name for a screen reader.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [RetroDesktopScrollArea](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
