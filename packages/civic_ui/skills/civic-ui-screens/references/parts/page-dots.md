# Page indicator dots: `CivicPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`CivicPagination`](pagination.md) for a long list.
- [`CivicStepIndicator`](step-progress.md) for steps that have names.

## How it is made

`CivicPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int selectedIndex`: The index of the current page.
- `ValueChanged<int>? onPageChanged`: Called with the index of a pressed mark; null makes the marks no buttons.
- `String Function(int, int)? pageLabel`: The name of a mark for a screen reader, from its number and the number of pages; "Page 2 of 5" in the app's language when null.

Has to be true: `pageCount > 0`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  static const pages = ['Cover', 'Notes', 'Credits'];
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Text(pages[page], style: context.civicText.headingM),
      CivicPageDots(
        pageCount: pages.length,
        selectedIndex: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
