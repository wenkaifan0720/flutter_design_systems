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

- `title`: Heading inside the sheet.
- `child`: Details shown below the heading.
- `onClose`: Handles the close button.

API: [FrostedBottomSheet](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBottomSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Delivery note and press Enter. Try Escape, then reopen the sheet and use its close action.
- **Screen readers.** Read from the sheet heading through the note and the dismiss action.
- **Direction and type.** Try larger type on the phone. On wider screens some looks present the same details on a centred surface.
