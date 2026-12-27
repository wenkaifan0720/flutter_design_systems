# Scroll area in Terminal

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/terminal.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/terminal.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/terminal.md) for rows that keep coming at the end, such as a chat.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Browse the stops

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermScrollArea(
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
  const TermApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The scroll position shared with the child scroll view.
- `child`: Supplies the contents of the component.
- `axis`: The direction the content scrolls.
- `visibility`: Controls when the scrollbar is visible.
- `semanticLabel`: Names the component for a screen reader.

API: [TermScrollArea](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
