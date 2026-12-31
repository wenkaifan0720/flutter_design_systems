# Bottom sheet in Brutalism

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/brutal.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/brutal.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/brutal.md) for a question that has to be answered.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Read a delivery note

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('Delivery note'),
    onPressed: () => showBrutalSheet<void>(
      context: context,
      builder: (context) => BrutalSheet(
        title: const Text('Delivery note'),
        onClose: () => Navigator.pop(context),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `builder`: Builds the content of the sheet.
- `barrierDismissible`: Whether a press outside closes the sheet.

API: [showBrutalSheet](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/showBrutalSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
