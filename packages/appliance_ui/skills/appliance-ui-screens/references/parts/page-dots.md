# Page indicator dots: `AppliancePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`AppliancePagination`](pagination.md) for a long list.
- [`ApplianceStepProgress`](step-progress.md) for steps that have names.

## How it is made

`AppliancePageDots(…)`

- `required int count`: The number of pages.
- `required int index`: The index of the current page.
- `ValueChanged<int>? onChanged`: Called with the index of the page the user pressed; null only shows the lights.

Has to be true: `count > 0 && index >= 0 && index < count`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      AppliancePageDots(
        count: titles.length,
        index: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
