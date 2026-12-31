# Side sheet: `showCarbonSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showCarbonBottomSheet`](bottom-sheet.md) on a phone.
- [`CarbonSplitView`](resizable-panels.md) for two views that are always open.
- [`CarbonDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCarbonSideSheet<T>(…)` gives `Future<T?>`: Shows a panel as high as the window at its `edge`, with a `title`, a close button and `footer` buttons, such as for filters or details.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `CarbonSheetEdge edge = CarbonSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 400`: The width of the sheet.

Used with it: [`CarbonButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton(
    onPressed: () => showCarbonSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
