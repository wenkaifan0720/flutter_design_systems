# Page indicator dots: `ExpressivePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`ExpressivePagination`](pagination.md) for a long list.
- [`ExpressiveStepProgress`](step-progress.md) for steps that have names.

## How it is made

`ExpressivePageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The current page, counted from 0.
- `ValueChanged<int>? onChanged`: Called with the index of a page the user chooses; null for dots that can't be pressed.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `pageCount >= 0`; `pageCount == 0 || (page >= 0 && page < pageCount)`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressivePageDots(
        pageCount: titles.length,
        page: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
