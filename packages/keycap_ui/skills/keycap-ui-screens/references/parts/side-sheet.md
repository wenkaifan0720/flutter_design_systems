# Side sheet: `showKeycapSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showKeycapBottomSheet`](bottom-sheet.md) on a phone.
- [`KeycapSplitView`](resizable-panels.md) for two views that are always open.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showKeycapSideSheet<T>(…)` gives `Future<T?>`: Shows a `KeycapSideSheet` over the page, and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`KeycapButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => KeycapButton(
    onPressed: () => showKeycapSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
