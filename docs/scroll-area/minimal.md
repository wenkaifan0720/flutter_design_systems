# Scroll area in Minimal

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/minimal.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/minimal.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/minimal.md) for rows that keep coming at the end, such as a chat.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Browse the stops

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseStops extends StatelessWidget {
  const BrowseStops({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: MinimalScrollArea(
      height: 150,
      semanticLabel: 'Route stops',
      alwaysShown: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var stop = 1; stop <= 12; stop++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Stop $stop'),
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `child`: The content.
- `controller`: The scroll position, when the caller holds it.
- `axis`: Which way it scrolls.
- `height`: Its height, for a vertical area in a page that scrolls itself.
- `width`: Its width, for a sideways area in a row.
- `alwaysShown`: Show the scrollbar whenever there is anything to scroll.
- `semanticLabel`: What a screen reader calls the region.
- `shape`: Chooses the outline of the component.
- `padding`: Space round the content, inside the scrolling.
- `focusNode`: The area's keyboard stop (the arrow and page keys scroll it).
- `autofocus`: Whether it takes focus when it first shows.

API: [MinimalScrollArea](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
