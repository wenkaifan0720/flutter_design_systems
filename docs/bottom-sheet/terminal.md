# Bottom sheet in Terminal

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/terminal.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/terminal.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/terminal.md) for a question that has to be answered.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Read a delivery note

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => TermButton(
    label: Text('Delivery note'),
    onPressed: () => showTermSheet<void>(
      context: context,
      builder: (sheet) => TermSheet(
        title: Text('Delivery note'),
        actions: [
          TermButton(
            label: Text('Done'),
            onPressed: () => Navigator.pop(sheet),
          ),
        ],
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `title`: Its title.
- `child`: Its content.
- `footer`: The text in the bottom of the frame; it says "esc close" in the app's language if you give none.

API: [TermSheet](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
