# Side sheet: `FrostedSheet.showSide`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`FrostedBottomSheet`](bottom-sheet.md) on a phone.
- [`FrostedResizable`](resizable-panels.md) for two views that are always open.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.

## How it is made

`FrostedSheet.showSide<T>(context, …)` gives `Future<T?>`: Raises a side sheet at `edge` over the whole app (the root navigator, `FrostedHost.navigatorOf`): a `FrostedSheet` headed by `title`, holding `builder`'s parts and `foot`'s acts, `width` wide.

- `BuildContext context`
- `required String title`: Heading in the side sheet.
- `required List<Widget> Function(BuildContext) builder`: Builds the list of file details.
- `List<Widget> Function(BuildContext)? foot`
- `RawSheetEdge edge = RawSheetEdge.end`
- `double width = FrostedChromeMetrics.sideSheetWidth`: Preferred width for the sheet.

Used with it: [`FrostedButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to RTL and open it again to see which edge it uses.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => FrostedSheet.showSide<void>(
      context,
      title: 'File details',
      builder: (_) => const [Text('Owner: Mara Chen\nLast edited: 14 June')],
    ),
    child: Text('File details'),
  );
}
```
