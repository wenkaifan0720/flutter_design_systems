# Bottom sheet in Material 3 Expressive

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/material_expressive.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/material_expressive.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material_expressive.md) for a question that has to be answered.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a delivery note

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('Delivery note'),
    onPressed: () => showExpressiveBottomSheet<void>(
      context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Delivery note'),
            const SizedBox(height: 12),
            const Text('Leave the parcel at the side door.'),
            const SizedBox(height: 12),
            ExpressiveFilledButton(
              child: Text('Done'),
              onPressed: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `builder`: Builds the content of the sheet.
- `skipPartiallyExpanded`: Whether the sheet opens at its full height at once.
- `useRootNavigator`: Whether the sheet is over the whole app, not only inside the nearest navigator.

API: [showExpressiveBottomSheet](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/showExpressiveBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
