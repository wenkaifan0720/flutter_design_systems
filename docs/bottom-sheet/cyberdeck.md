# Bottom sheet in Cyberpunk

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/cyberdeck.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/cyberdeck.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) for a question that has to be answered.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `footer`: The buttons at the bottom of the sheet.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `initialSize`: The height the sheet opens at, as a fraction of the screen's height.
- `sheetController`: Opens, moves and closes the sheet from code.
- `enableDrag`: Whether the user can drag the sheet.

API: [showCyberdeckBottomSheet](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/showCyberdeckBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
