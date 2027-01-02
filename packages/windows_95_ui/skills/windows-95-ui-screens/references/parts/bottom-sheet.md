# Bottom sheet: `showWin95BottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showWin95SideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showWin95ActionSheet`](action-sheet.md) for a few commands on one item.
- [`showWin95Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWin95BottomSheet<T>(…)` gives `Future<T?>`: Opens a `Win95Sheet` at the bottom of the screen and returns what it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `bool showCloseButton = true`: Whether the sheet has a close button.
- `String? semanticLabel`: The name of the sheet for a screen reader.

Used with it: [`Win95Button`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => Win95Button(
    onPressed: () => showWin95BottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
