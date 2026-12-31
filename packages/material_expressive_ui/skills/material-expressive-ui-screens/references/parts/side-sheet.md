# Side sheet: `ExpressiveSheet.show`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showExpressiveBottomSheet`](bottom-sheet.md) on a phone.
- [`ExpressiveResizable`](resizable-panels.md) for two views that are always open.
- [`ExpressiveDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ExpressiveSheet.show<T>(context, …)` gives `Future<T?>`: Opens a sheet from the side over the whole app, and returns what it closes with.

- `BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `String? title`: The title.
- `List<Widget> actions = const <Widget>[]`: The buttons at the bottom.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it is on.
- `double width = 360`: The width of the sheet.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`ExpressiveFilledButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('File details'),
    onPressed: () => ExpressiveSheet.show<void>(
      context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
