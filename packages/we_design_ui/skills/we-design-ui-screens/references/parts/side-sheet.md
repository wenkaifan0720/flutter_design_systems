# Side sheet: `showWeSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showWeBottomSheet`](bottom-sheet.md) on a phone.
- [`WeSplitView`](resizable-panels.md) for two views that are always open.
- [`showWeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWeSideSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the side of the window and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 320`: The width of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `bool showCloseButton = true`: Whether the sheet has a close button.
- `bool flush = false`: Whether the content reaches the edges, as a list does.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`WeButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => WeButton(
    onPressed: () => showWeSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
