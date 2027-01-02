# Scroll area in Mac OS 9

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/mac_os_9.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/mac_os_9.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/mac_os_9.md) for rows that keep coming at the end, such as a chat.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Browse the stops

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      child: MacOs9ScrollArea(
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
  const MacOs9App(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The controller of the scroll view that goes up and down; null gives it one.
- `horizontalController`: The controller of the scroll view that goes sideways; null for none.
- `alwaysShown`: Whether the bars stay, empty, when there is nothing to scroll.
- `step`: How far a press on an arrow scrolls up or down (`MacOs9Scrollbar.step`).
- `semanticLabel`: What screen readers call it; null for no name.
- `child`: The scroll view.

API: [MacOs9ScrollArea](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9ScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
