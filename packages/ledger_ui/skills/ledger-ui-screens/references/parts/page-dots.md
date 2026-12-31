# Page indicator dots: `LedgerPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`LedgerPagination`](pagination.md) for a long list.
- [`LedgerStepProgress`](step-progress.md) for steps that have names.

## How it is made

`LedgerPageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int page`: The current page, from 0.
- `ValueChanged<int>? onChanged`: Called with the page that is pressed; null makes them only marks.

Has to be true: `pageCount > 0`; `page >= 0 && page < pageCount`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The mark goes with the page.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerPageDots(
        pageCount: titles.length,
        page: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
