# Scroll area in Civic

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/civic.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/civic.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/civic.md) for rows that keep coming at the end, such as a chat.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Browse the stops

Tab reaches the region; the arrow keys, Page Up and Page Down scroll it.

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});
  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final stops = ScrollController();
  @override
  void dispose() {
    stops.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: CivicScrollArea(
      controller: stops,
      focusable: true,
      semanticLabel: 'Route stops',
      child: ListView(
        controller: stops,
        children: [
          for (var stop = 1; stop <= 12; stop++)
            CivicListRow(title: Text('Stop $stop')),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The controller of the scroll view in `child`.
- `child`: The scroll view, with `controller`.
- `axis`: The direction in which it scrolls.
- `focusable`: Whether it takes the focus, to scroll it with the keyboard.
- `semanticLabel`: The name for a screen reader.

API: [CivicScrollArea](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
