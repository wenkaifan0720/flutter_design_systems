# Bottom sheet: `showCyberdeckBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showCyberdeckSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showCyberdeckActionSheet`](action-sheet.md) for a few commands on one item.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCyberdeckBottomSheet<T>(…)` gives `Future<T?>`: Shows `builder`'s content in a `CyberdeckSheet` standing on the screen's bottom on phones (`< 600 px`), over the shell's navigation bar and any page footer, or as a centered `CyberdeckDialog` at tablet and desktop widths.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `double? initialSize`: The height the sheet opens at, as a fraction of the screen's height.
- `RawBottomSheetController? sheetController`: Opens, moves and closes the sheet from code.
- `bool enableDrag = true`: Whether the user can drag the sheet.

## Its pieces

`RawBottomSheetController()`: Resizes an open `RawBottomSheetRoute` from outside.

Used with it: [`CyberdeckButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton(
    onPressed: () => showCyberdeckBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
