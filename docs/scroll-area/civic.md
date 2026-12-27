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

- `controller`: The scroll view’s controller, which the scrollbar follows.
- `child`: The scroll view.
- `axis`: Which way it scrolls.
- `focusable`: Lets the keys scroll it where nothing inside takes the focus.
- `semanticLabel`: Names the region for a screen reader.

API: [CivicScrollArea](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
