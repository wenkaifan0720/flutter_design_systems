# Bottom sheet in Frosted Glass

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/frosted.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/frosted.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md) for a question that has to be answered.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read a delivery note

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => showFrostedBottomSheet<void>(
      context,
      builder: (sheetContext) => FrostedBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
    child: Text('Delivery note'),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `title`: The title; null shows only the close button.
- `child`: The content.
- `onClose`: Called by the close button; null closes the sheet.

API: [FrostedBottomSheet](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBottomSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
