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
- `controller`: The scroll controller; null creates one.
- `axis`: The direction it scrolls in.
- `height`: Its height, which it needs on a page that scrolls the same way.
- `width`: Its width, which it needs in a row when it scrolls sideways.
- `alwaysShown`: Whether the scroll bar always shows.
- `semanticLabel`: The name for a screen reader.
- `shape`: The shape it is cut to; the theme's small one when null.
- `padding`: The space around `child`, which scrolls with it.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [MinimalScrollArea](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
