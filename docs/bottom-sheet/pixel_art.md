# Bottom sheet in Pixel

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/pixel_art.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/pixel_art.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md) for a question that has to be answered.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read a delivery note

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const PixelText('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `title`: Heading at the top of the panel, beside its close key.
- `builder`: Builds the content inside the sheet.
- `footer`: Keys along the sheet's foot, the main one last.
- `barrierDismissible`: Whether a press on the scrim closes it.
- `maxWidth`: Its widest on a wide screen, in art pixels.

API: [showPixelBottomSheet](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/showPixelBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
