# Page indicator dots: `SketchPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`SketchPagination`](pagination.md) for a long list.
- [`SketchStepProgress`](step-progress.md) for steps that have names.

## How it is made

`SketchPageDots(…)`

- `required int pageCount`: How many pages.
- `required int page`: The index of the current page.
- `ValueChanged<int>? onPageChanged`: Called with the index of the pressed page; null only shows the dots.

Has to be true: `page >= 0 && page < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
