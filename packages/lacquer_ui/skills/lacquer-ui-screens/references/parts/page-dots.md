# Page indicator dots: `LacquerPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`LacquerPagination`](pagination.md) for a long list.
- [`LacquerStepProgress`](step-progress.md) for steps that have names.

## How it is made

`LacquerPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The current page, counted from 0.
- `ValueChanged<int>? onPageChanged`: Called with the index of the page that is pressed; null for dots that only show the page.

Has to be true: `page >= 0 && page < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
