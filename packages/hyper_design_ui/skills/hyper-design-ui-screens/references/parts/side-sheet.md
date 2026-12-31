# Side sheet: `showHyperSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showHyperBottomSheet`](bottom-sheet.md) on a phone.
- [`HyperSplitView`](resizable-panels.md) for two views that are always open.
- [`showHyperDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHyperSideSheet<T>(…)` gives `Future<T?>`: Opens a `HyperSideSheet` that `builder` builds, and returns what it was closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `bool showCloseButton = true`: Whether the sheet has a close button.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`HyperButton`](button.md), [`HyperCard`](card.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const HyperCard(
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: const Text('File details'),
  );
}
```
