# Bottom sheet in Backlit

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/backlit.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/backlit.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/backlit.md) for a question that has to be answered.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Read a delivery note

Drag the sheet down, press Escape or tap beside it to put it away.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => BacklitButton(
    onPressed: () => showBacklitBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the sheet's content.
- `title`: The sheet's heading, with a close button beside it.
- `snapSizes`: Heights the sheet rests at, as fractions of the screen.
- `barrierDismissible`: Whether a tap outside closes it.
- `maxWidth`: The widest the sheet grows on a large screen.
- `actions`: Buttons at the foot of the sheet.
- `showCloseButton`: Whether the close button stands beside the title.
- `semanticLabel`: Names the sheet for a screen reader when it has no title.

API: [showBacklitBottomSheet](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/showBacklitBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Delivery note and press Enter. Try Escape, then reopen the sheet and use its close action.
- **Screen readers.** Read from the sheet heading through the note and the dismiss action.
- **Direction and type.** Try larger type on the phone. On wider screens some looks present the same details on a centred surface.
