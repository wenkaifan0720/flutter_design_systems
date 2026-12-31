# Page indicator dots: `AuroraPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`AuroraPagination`](pagination.md) for a long list.
- [`AuroraStepProgress`](step-progress.md) for steps that have names.

## How it is made

`AuroraPageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int page`: The open page, from 0.
- `ValueChanged<int>? onPageChanged`: Called with the page of the dot that is pressed; null: they can't be pressed.
- `String Function(int, int)? pageLabel`: What a screen reader reads for a dot, from its page and the number of pages.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
