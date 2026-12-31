# Side sheet: `showSketchSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showSketchBottomSheet`](bottom-sheet.md) on a phone.
- [`SketchSplitView`](resizable-panels.md) for two views that are always open.
- [`SketchDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showSketchSideSheet<T>(…)` gives `Future<T?>`: Shows the content of `builder` in a sheet at one side of the window, as high as the window, and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `SketchSheetEdge edge = SketchSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 400`: The width of the sheet.

Used with it: [`SketchButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => SketchButton(
    onPressed: () => showSketchSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
