# Page indicator dots: `MacOs9PageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`MacOs9Pagination`](pagination.md) for a long list.
- [`MacOs9StepProgress`](step-progress.md) for steps that have names.

## How it is made

`MacOs9PageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int page`: The open page; the first is 0.
- `ValueChanged<int>? onPageChanged`: Called with the page whose dot is pressed.
- `String Function(int, int)? pageLabel`: What a screen reader calls a page; "Page 1 of 3" without it.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9PageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
