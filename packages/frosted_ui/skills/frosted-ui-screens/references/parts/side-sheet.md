# Side sheet: `FrostedSheet.showSide`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`FrostedBottomSheet`](bottom-sheet.md) on a phone.
- [`FrostedResizable`](resizable-panels.md) for two views that are always open.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.

## How it is made

`FrostedSheet.showSide<T>(context, …)` gives `Future<T?>`: Shows a side sheet at `edge` over the whole app and completes with its result, or null when it is dismissed.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`: Builds the content of the sheet.
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge of the window: at the end, or at the start.
- `double width = FrostedChromeMetrics.sideSheetWidth`: The width of the sheet.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`FrostedButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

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
