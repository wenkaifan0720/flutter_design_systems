# Side sheet: `showNeumorphicSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`NeumorphicBottomSheet`](bottom-sheet.md) on a phone.
- [`NeumorphicResizable`](resizable-panels.md) for two views that are always open.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNeumorphicSheet<T>(context, …)` gives `Future<T?>`: Opens a `NeumorphicSheet` at the `edge` of the page and completes with the value it is closed with.

- `BuildContext context`: A context inside the app, below its navigator.
- `required Widget Function(BuildContext, void Function()) builder`: Builds the content of the sheet, with a function that closes it.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`NeumorphicButton`](button.md), [`NeumorphicSheet`](over-the-page.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    child: Text('File details'),
    onPressed: () => showNeumorphicSheet<void>(
      context,
      builder: (_, close) => NeumorphicSheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
