# Page indicator dots: `MinimalPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`MinimalPagination`](pagination.md) for a long list.
- [`MinimalStepProgress`](step-progress.md) for steps that have names.

## How it is made

`MinimalPageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int page`: The current page, counted from 0.
- `ValueChanged<int>? onPageChanged`: Called with the page before or after the current one; null shows only the dots.
- `double? position`: Where a swipe is, in pages: 1.5 is half way from the second to the third.

Has to be true: `pageCount > 0`; `page >= 0 && page < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
