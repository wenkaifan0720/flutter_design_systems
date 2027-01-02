# Bottom sheet in Mac OS 9

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/mac_os_9.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/mac_os_9.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/mac_os_9.md) for a question that has to be answered.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read a delivery note

On a computer it opens as a dialog.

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `actions`: The buttons at the bottom of the sheet.
- `snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `semanticLabel`: The name of the sheet for a screen reader.

API: [showMacOs9BottomSheet](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/showMacOs9BottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
