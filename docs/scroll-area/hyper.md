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

- `controller`: The scroll controller of `child`.
- `child`: The scroll view.
- `axis`: Whether it scrolls down or sideways.
- `alwaysShown`: Whether the scroll bar is always visible.
- `focusable`: Whether the area can have the keyboard focus.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `HyperThemeData.scrollAreaStyle`: the colour of the bar, and the corners of the line around the area while it has the focus.

API: [HyperScrollArea](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
