# Side sheet: `showWin95SideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showWin95BottomSheet`](bottom-sheet.md) on a phone.
- [`Win95SplitView`](resizable-panels.md) for two views that are always open.
- [`showWin95Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWin95SideSheet<T>(…)` gives `Future<T?>`: Opens a window at the side of the app, as high as the app, for more about something or for a longer form.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `int width = 300`: The width of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.

Used with it: [`Win95Button`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => Win95Button(
    onPressed: () => showWin95SideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
