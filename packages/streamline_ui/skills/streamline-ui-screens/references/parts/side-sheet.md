# Side sheet: `showStreamlineSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showStreamlineBottomSheet`](bottom-sheet.md) on a phone.
- [`StreamlineSplitView`](resizable-panels.md) for two views that are always open.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStreamlineSideSheet<T>(…)` gives `Future<T?>`: Shows a `StreamlineSideSheet` with what `builder` builds, over a darkened page.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`StreamlineButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton(
    onPressed: () => showStreamlineSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
