# Page indicator dots: `FrostedPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`FrostedPagination`](pagination.md) for a long list.
- [`FrostedStepProgress`](step-progress.md) for steps that have names.

## How it is made

`FrostedPageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int selectedIndex`: The index of the current page, from 0.
- `required String semanticLabel`: Its name for a screen reader.
- `ValueChanged<int>? onChanged`: Called with the index of the pressed dot; null for dots that can't be pressed.
- `ValueListenable<double>? position`: Where the pages are at the moment: 1.5 is half way from the second to the third, and after the last comes the first, as in a carousel.

Has to be true: `pageCount > 0`; `selectedIndex >= 0 && selectedIndex < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedPageDots(
        pageCount: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
