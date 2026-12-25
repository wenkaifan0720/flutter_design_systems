# Page indicator dots: `FrostedPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`FrostedPagination`](pagination.md) for a long list.
- [`FrostedStepProgress`](step-progress.md) for steps that have names.

## How it is made

`FrostedPageDots(…)`

- `required int pageCount`: Total number of pages.
- `required int selectedIndex`: Zero-based position of the current page.
- `required String semanticLabel`: What a screen reader calls the pages.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.
- `ValueListenable<double>? position`: Where the pages are, in pages, frame by frame (1.5 is half way from the second to the third; past the last it runs on towards the first, as a looping carousel's does).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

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
