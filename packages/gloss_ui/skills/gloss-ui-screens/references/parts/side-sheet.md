# Side sheet: `showGlossSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showGlossSheet`](bottom-sheet.md) on a phone.
- [`GlossSplitView`](resizable-panels.md) for two views that are always open.
- [`GlossDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showGlossSideSheet<T>(…)` gives `Future<T?>`: Shows a sheet with `builder`'s content at the side, as tall as the page, with its `title` and a close button.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `WidgetBuilder? footerBuilder`: Builds what stays below the content.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`GlossButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => GlossButton(
    child: Text('File details'),
    onPressed: () => showGlossSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
