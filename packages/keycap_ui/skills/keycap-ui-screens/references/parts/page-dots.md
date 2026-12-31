# Page indicator dots: `KeycapPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`KeycapPagination`](pagination.md) for a long list.
- [`KeycapStepProgress`](step-progress.md) for steps that have names.

## How it is made

`KeycapPageDots(…)`

- `required int pageCount`: How many pages.
- `required int page`: The index of the current page, from 0.
- `ValueChanged<int>? onPageChanged`: Called with the index of the page to show; null only shows the dots.

Has to be true: `page >= 0 && page < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
