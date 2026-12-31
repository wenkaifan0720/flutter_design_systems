# Bottom sheet in Material (Flutter)

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/material.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material.md) for a question that has to be answered.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read a delivery note

```dart
import 'package:material_ui/material_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery note',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Leave the parcel at the side door.'),
          ],
        ),
      ),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ReadDeliveryNote())),
  ),
);
```

## Parameters

- `context`: Where the sheet opens.
- `builder`: Builds the sheet's content.
- `showDragHandle`: Whether a handle shows at the top of the sheet.
- `isScrollControlled`: Whether the sheet may grow past half the screen.
- `isDismissible`: Whether a tap outside closes the sheet.
- `enableDrag`: Whether a downward drag closes the sheet.

API: [showModalBottomSheet](https://pub.dev/documentation/material_ui/latest/material_ui/showModalBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
