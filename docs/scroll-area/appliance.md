# Scroll area in Appliance

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [Pagination](https://wenkaifan0720.github.io/flutter_design_systems/docs/pagination/appliance.md) for a long list in numbered pages.
- [Carousel](https://wenkaifan0720.github.io/flutter_design_systems/docs/carousel/appliance.md) for a few items people look at one at a time.
- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/appliance.md) for rows that keep coming at the end, such as a chat.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Browse the stops

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: ApplianceScrollArea(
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
  const ApplianceApp(
    home: Center(child: BrowseStops()),
  ),
);
```

## Parameters

- `controller`: The controller, which the scroll view in `child` must use too; you create it and dispose it.
- `child`: The scroll view.
- `axis`: The direction in which it scrolls.
- `semanticLabel`: The name for a screen reader.

API: [ApplianceScrollArea](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceScrollArea-class.html)

## Shared behaviour

- **Keyboard and focus.** An area with nothing to press in it is a Tab stop: the arrow keys, Page Up, Page Down, Home and End scroll it.
- **Screen readers.** Give the area a name. It scrolls along as its content is read.
- **Direction and type.** With larger text less of the content fits, and there is more to scroll.
