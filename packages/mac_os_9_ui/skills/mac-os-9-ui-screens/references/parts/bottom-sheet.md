# Bottom sheet: `showMacOs9BottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showMacOs9SideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showMacOs9ActionSheet`](action-sheet.md) for a few commands on one item.
- [`showMacOs9Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMacOs9BottomSheet<T>(…)` gives `Future<T?>`: Opens a `MacOs9Sheet` at the bottom of the screen, or a dialog in a window at least 600 wide, and returns what it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `List<Widget> leadingActions = const []`
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.

Used with it: [`MacOs9Button`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Button(
    onPressed: () => showMacOs9BottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
