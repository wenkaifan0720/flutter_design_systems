# Page indicator dots: `HologramPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`HologramPagination`](pagination.md) for a long list.
- [`HologramStepProgress`](step-progress.md) for steps that have names.

## How it is made

`HologramPageDots(…)`

- `required int pageCount`: The number of pages.
- `required int page`: The index of the current page, from 0.
- `ValueChanged<int>? onPageChanged`: Called with the index of the chosen page; null shows the dots only.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});

  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  static const titles = ['Cover', 'Notes', 'Credits'];
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(titles[page]),
      const SizedBox(height: 12),
      HologramPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
