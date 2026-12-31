# Bottom sheet: `showHyperBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showHyperSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showHyperActionSheet`](action-sheet.md) for a few commands on one item.
- [`showHyperDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHyperBottomSheet<T>(…)` gives `Future<T?>`: Opens a `HyperSheet` that `builder` builds, and returns what it was closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> actions = const []`: The buttons at the bottom of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `Widget? trailing`: `trailing` is at the end of the title, such as a button that saves, or a menu.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `bool showCloseButton = true`: Whether the sheet has a close button.
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `double maxWidth = 560`: The largest width of the sheet, on a wide screen.

Used with it: [`HyperButton`](button.md), [`HyperCard`](card.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) =>
          const HyperCard(child: Text('Leave the parcel at the side door.')),
    ),
    child: const Text('Delivery note'),
  );
}
```
