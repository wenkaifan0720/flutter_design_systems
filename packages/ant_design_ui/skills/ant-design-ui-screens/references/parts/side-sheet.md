# Side sheet: `showAntDrawer`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showAntPopup`](bottom-sheet.md) on a phone.
- [`AntSplitter`](resizable-panels.md) for two views that are always open.
- [`showAntModal`](dialog.md) for a question that has to be answered.

## How it is made

`showAntDrawer<T>(…)` gives `Future<T?>`: Opens an `AntDrawer` that slides in from `edge` and shows what `builder` builds.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `Widget? extra`: A widget at the end of the title, such as a button.
- `Widget? footer`: A widget at the bottom that doesn't scroll with the content.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `AntDrawerEdge edge = AntDrawerEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 378`: The width of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `bool showCloseButton = true`: Whether the sheet has a close button.

Used with it: [`AntButton`](icon-button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntDrawer<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
