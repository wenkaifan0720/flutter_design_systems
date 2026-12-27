# Scroll area in Nothing OS

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/nothing.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/nothing.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/nothing.md) for rows that keep coming at the end, such as a chat.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Browse the stops

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      child: NothingScrollArea(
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
  const NothingApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The scroll controller of the content.
- `child`: The scrolling content, such as a `ListView`.
- `axis`: The direction it scrolls in.
- `alwaysShown`: Whether the scroll bar is always visible. Otherwise it shows while you scroll or point at it.
- `focusable`: Whether the area can take the focus, to scroll with the keyboard.
- `semanticLabel`: The name of the area, for a screen reader.

API: [NothingScrollArea](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
