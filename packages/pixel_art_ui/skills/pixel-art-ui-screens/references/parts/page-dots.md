# Page indicator dots: `PixelPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`PixelPagination`](pagination.md) for a long list.
- [`PixelStepProgress`](step-progress.md) for steps that have names.

## How it is made

`PixelPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The index of the current page.
- `ValueChanged<int>? onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.

Has to be true: `page >= 0 && page < pageCount`.

Used with it: [`PixelGapY`](page.md).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});

  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(titles[page]),
      const PixelGapY(6),
      PixelPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
