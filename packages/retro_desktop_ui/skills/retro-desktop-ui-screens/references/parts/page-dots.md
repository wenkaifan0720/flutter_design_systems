# Page indicator dots: `RetroDesktopPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`RetroDesktopPagination`](pagination.md) for a long list.
- [`RetroDesktopStepProgress`](step-progress.md) for steps that have names.

## How it is made

`RetroDesktopPageDots(…)`

- `required int count`: How many pages there are.
- `required int selectedIndex`: The open page.
- `required String semanticLabel`: The name for a screen reader.
- `ValueChanged<int>? onChanged`: Called with the new value; null disables it.

Has to be true: `count > 0`; `selectedIndex >= 0 && selectedIndex < count`.

Used with it: [`RetroDesktopSurface`](page.md).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        RetroDesktopPageDots(
          count: titles.length,
          selectedIndex: page,
          semanticLabel: 'Guide pages',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    ),
  );
}
```
