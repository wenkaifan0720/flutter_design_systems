# Page indicator dots: `NeumorphicPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`NeumorphicPagination`](pagination.md) for a long list.
- [`NeumorphicStepProgress`](step-progress.md) for steps that have names.

## How it is made

`NeumorphicPageDots(…)`

- `required int count`: How many pages there are.
- `required int selectedIndex`: The index of the current page.
- `required String semanticLabel`: The name for a screen reader.
- `ValueChanged<int>? onChanged`: Called with the index of the page to show; null only shows the dots.
- `bool individualTargets = true`: Whether each dot can be pressed by itself.

Has to be true: `count >= 0`; `selectedIndex >= 0`; `count == 0 || selectedIndex < count`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicPageDots(
        count: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
