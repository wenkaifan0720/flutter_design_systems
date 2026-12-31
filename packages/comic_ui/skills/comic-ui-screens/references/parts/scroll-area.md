# Scroll area: `ComicScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`ComicPagination`](pagination.md) for a long list in numbered pages.
- [`ComicCarouselView`](carousel.md) for a few items people look at one at a time.
- [`ComicFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`ComicScrollArea(…)`

- `required ScrollController controller`: The controller of `child`.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: The direction it scrolls in.
- `RawScrollbarVisibility visibility = RawScrollbarVisibility.auto`: When the scroll bar shows.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawScrollbarVisibility`: `auto`, `always`, `never`

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicScrollArea(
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
