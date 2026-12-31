# Page indicator dots: `TermPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`TermPagination`](pagination.md) for a long list.
- [`TermSteps`](step-progress.md) for steps that have names.

## How it is made

`TermPageDots(…)`

- `required int count`: How many pages there are.
- `required int index`: The open page, from 0.
- `ValueChanged<int>? onChanged`: Called with the page whose dot is pressed; null makes the dots only a mark.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermPageDots(
        count: titles.length,
        index: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
