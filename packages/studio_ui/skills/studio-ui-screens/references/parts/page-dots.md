# Page indicator dots: `StudioPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`StudioPagination`](pagination.md) for a long list.
- [`StudioStepProgress`](step-progress.md) for steps that have names.

## How it is made

`StudioPageDots(…)`

- `required int count`: How many pages there are.
- `required int index`: The index of the current page.
- `ValueChanged<int>? onChanged`: Called with the index of the page the user pressed; null only shows where the user is.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioPageDots(
        count: titles.length,
        index: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
