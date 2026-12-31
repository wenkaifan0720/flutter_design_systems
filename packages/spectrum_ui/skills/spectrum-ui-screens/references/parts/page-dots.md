# Page indicator dots: `SpectrumPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`SpectrumPagination`](pagination.md) for a long list.
- [`SpectrumStepProgress`](step-progress.md) for steps that have names.

## How it is made

`SpectrumPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The current page; the first is 0.
- `ValueChanged<int>? onPageChanged`: Called with the page of the pressed dot; when null, the dots only show the page.
- `String Function(int, int)? pageLabel`: The name of a dot for a screen reader; such as "Page 2 of 5" in the app's language when null.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
