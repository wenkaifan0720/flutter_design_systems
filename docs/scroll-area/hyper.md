# Scroll area in HyperOS

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/hyper.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/hyper.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/hyper.md) for rows that keep coming at the end, such as a chat.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Browse the stops

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    child: HyperCard(
      child: SizedBox(
        height: 150,
        child: HyperScrollArea(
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
  const HyperApp(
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
- `style`: `backgroundColor` is the colour of the scroll bar.

API: [HyperScrollArea](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the region. Try Arrow Down, Page Down and End to reach later stops, then Home to return.
- **Screen readers.** Read the region’s name, then browse the stops in sequence. Scrolling brings later stops into view.
- **Direction and type.** The sequence keeps its top-to-bottom order in RTL. At 200% fewer stops fit before you scroll.
