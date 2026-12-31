# Side sheet: `showPixelSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showPixelBottomSheet`](bottom-sheet.md) on a phone.
- [`PixelSplitView`](resizable-panels.md) for two views that are always open.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelSideSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the side of the window, with the content of `builder`.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `int width = 180`: The width of the sheet, in art pixels.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.

Used with it: [`PixelButton`](button.md), [`PixelText`](drawn-in-pixels.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const PixelText('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
