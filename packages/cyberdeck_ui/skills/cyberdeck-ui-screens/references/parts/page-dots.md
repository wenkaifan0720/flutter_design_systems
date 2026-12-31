# Page indicator dots: `CyberdeckPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`CyberdeckPagination`](pagination.md) for a long list.
- [`CyberdeckStepProgress`](step-progress.md) for steps that have names.

## How it is made

`CyberdeckPageDots(…)`

- `required int count`: How many pages there are.
- `required int selectedIndex`: The index of the current page.
- `ValueChanged<int>? onChanged`: Called with the index of a pressed dot; null: they can't be pressed.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckPageDots(
        count: titles.length,
        selectedIndex: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
