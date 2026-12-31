# Side sheet: `showRetroDesktopSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`RetroDesktopBottomSheet`](bottom-sheet.md) on a phone.
- [`RetroDesktopResizable`](resizable-panels.md) for two views that are always open.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showRetroDesktopSheet<T>(context, …)` gives `Future<T?>`: Opens a `RetroDesktopSheet` at the `edge` of the screen, and returns what it was closed with.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title of the sheet.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 360`: The width of the sheet.
- `Widget? icon`: `icon` is before the title.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('File details'),
      onPressed: () => showRetroDesktopSheet<void>(
        context,
        title: 'File details',
        builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
