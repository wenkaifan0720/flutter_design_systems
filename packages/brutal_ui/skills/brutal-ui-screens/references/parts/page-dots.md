# Page indicator dots: `BrutalPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`BrutalPagination`](pagination.md) for a long list.
- [`BrutalStepProgress`](step-progress.md) for steps that have names.

## How it is made

`BrutalPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The index of the current page, from 0.
- `ValueChanged<int>? onPageChanged`: Called with the index of a page on a tap; null when the squares are no buttons.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      const SizedBox(height: 12),
      BrutalPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
