# Page indicator dots: `StreamlinePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`StreamlinePagination`](pagination.md) for a long list.
- [`StreamlineStepProgress`](step-progress.md) for steps that have names.

## How it is made

`StreamlinePageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The index of the open page.
- `ValueChanged<int>? onPageChanged`: Called with the index of the pressed page; null only shows the dots.
- `String Function(int, int)? pageLabel`: The name of a page for a screen reader; null says "Slide 2 of 4" in the user's language.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlinePageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
