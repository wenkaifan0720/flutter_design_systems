# Bottom sheet in Cyberdeck

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/cyberdeck.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cyberdeck.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) for a question that has to be answered.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read a delivery note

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

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `builder`: Builds the content inside the sheet.
- `title`: Heading at the top of the panel, in capitals.
- `footer`: Keys along the sheet’s foot, the main one last.
- `barrierDismissible`: Whether a tap on the scrim closes the sheet.
- `snapSizes`: Heights the sheet rests at, as shares of the screen.
- `initialSize`: The share of the screen the sheet opens at.
- `sheetController`: Opens, moves and closes the sheet from code.
- `enableDrag`: Whether the sheet follows a drag.

API: [showCyberdeckBottomSheet](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/showCyberdeckBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Delivery note and press Enter. Try Escape, then reopen the sheet and use its close action.
- **Screen readers.** Read from the sheet heading through the note and the dismiss action.
- **Direction and type.** Try larger type on the phone. On wider screens some looks present the same details on a centred surface.
