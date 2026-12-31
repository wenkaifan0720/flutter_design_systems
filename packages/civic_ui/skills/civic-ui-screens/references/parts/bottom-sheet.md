# Bottom sheet: `showCivicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showCivicSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showCivicActionSheet`](action-sheet.md) for a few commands on one item.
- [`CivicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCivicBottomSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the bottom of the screen, for a short task such as a filter.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `double? initialSize`: The height the sheet opens at, as a fraction of the screen's height.
- `bool isDismissible = true`: Whether the user can close the sheet without one of its buttons.
- `bool enableDrag = true`: `enableDrag` is whether it can be dragged; it then has a handle at its top.
- `bool showClose = true`: `showClose` is whether it has a close button.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

Used with it: [`CivicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (context) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
