# Side sheet: `showCivicSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showCivicBottomSheet`](bottom-sheet.md) on a phone.
- [`CivicSplitView`](resizable-panels.md) for two views that are always open.
- [`CivicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCivicSideSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the side of the page, such as for the filters of a list.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 400`: The width of the sheet.
- `bool isDismissible = true`: `isDismissible` is whether a press outside and Escape close it.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? semanticLabel`: The name of the sheet for a screen reader.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`CivicButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:civic_ui/civic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (context) =>
          const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
