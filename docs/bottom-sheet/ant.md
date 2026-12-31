# Bottom sheet in Ant Design

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/ant.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/ant.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ant.md) for a question that has to be answered.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read a delivery note

Drag the sheet down, press Escape or tap outside it to close it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntPopup<void>(
      context: context,
      semanticLabel: 'Delivery note',
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 48, 32),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `semanticLabel`: The name of the sheet for a screen reader.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `showCloseButton`: Whether the sheet has a close button.

API: [showAntPopup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntPopup.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
