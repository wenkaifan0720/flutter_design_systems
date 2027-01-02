# Scroll area: `Win95ScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`Win95Pagination`](pagination.md) for a long list in numbered pages.
- [`Win95CarouselView`](carousel.md) for a few items people look at one at a time.
- [`Win95FollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`Win95ScrollArea(…)`

- `ScrollController? controller`: The controller of the scroll view that goes up and down; null gives it one.
- `ScrollController? horizontalController`: The controller of the scroll view that goes sideways; null for none.
- `bool alwaysShown = false`: Whether the bars stay, switched off, when there is nothing to scroll.
- `double? step`: How far a press on a button scrolls up or down (`Win95Scrollbar.step`).
- `String? semanticLabel`: What screen readers call it; null for no name.
- `required Widget child`: The scroll view.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      child: Win95ScrollArea(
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
