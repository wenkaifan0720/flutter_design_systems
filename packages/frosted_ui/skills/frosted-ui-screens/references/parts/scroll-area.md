# Scroll area: `FrostedScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`FrostedPagination`](pagination.md) for a long list in numbered pages.
- [`FrostedCarouselView`](carousel.md) for a few items people look at one at a time.

## How it is made

`FrostedScrollArea(…)`

- `required ScrollController controller`: The scroll position shared with the child scroll view.
- `required Widget child`: Supplies the contents of the component.
- `Axis axis = Axis.vertical`: The direction the content scrolls.
- `bool alwaysShown = false`: Keeps the scrollbar visible while there is content to scroll.
- `bool focusable = true`: Allows the region to receive keyboard focus.
- `String? semanticLabel`: The label exposed to a screen reader.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedScrollArea(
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
```
