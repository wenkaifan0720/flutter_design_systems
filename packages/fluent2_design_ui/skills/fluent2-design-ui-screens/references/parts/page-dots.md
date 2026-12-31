# Page indicator dots: `Fluent2PageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`Fluent2Pagination`](pagination.md) for a long list.
- [`Fluent2StepProgress`](step-progress.md) for steps that have names.

## How it is made

`Fluent2PageDots(…)`

- `required int count`: The number of pages.
- `required int selectedIndex`: The index of the current page.
- `required String semanticLabel`: The name for a screen reader.
- `ValueChanged<int>? onChanged`: Called with the index of a pressed dot; null makes the dots no buttons.
- `double? position`: The position while the pages move, such as 1.5 between the second and the third page.

Has to be true: `count > 0`; `selectedIndex >= 0 && selectedIndex < count`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2PageDots(
        count: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
