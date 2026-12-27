# Scroll area in Keycap

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/keycap.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/keycap.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/keycap.md) for rows that keep coming at the end, such as a chat.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Browse the stops

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapScrollArea(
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
  const KeycapApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The scroll view's controller.
- `child`: The scroll view.
- `axis`: Which way it scrolls.
- `semanticLabel`: Its name, for a screen reader.

API: [KeycapScrollArea](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
