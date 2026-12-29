# Bottom sheet in Streamline

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/streamline.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/streamline.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/streamline.md) for a question that has to be answered.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read a delivery note

The sheet slides up on an enamel plate; drag the grip, press Escape or the close key to put it away.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton(
    onPressed: () => showStreamlineBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the sheet's content.
- `title`: The sheet's heading, with a close key beside it.
- `footer`: Keys at the foot of the sheet.
- `snapSizes`: Heights the sheet rests at, as fractions of the screen.
- `barrierDismissible`: Whether a tap outside closes it.
- `maxWidth`: The widest the sheet grows on a large screen.

API: [showStreamlineBottomSheet](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
