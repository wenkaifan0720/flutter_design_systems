# Bottom sheet in Civic

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/civic.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/civic.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) for a question that has to be answered.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read a delivery note

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (context) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: Where the sheet is raised from.
- `builder`: Builds what the sheet holds.
- `title`: Names the sheet, as its heading.
- `actions`: Buttons at the sheet’s foot.
- `snapSizes`: The heights the sheet rests at, as shares of the screen.
- `isDismissible`: Whether a tap on the scrim closes it.

API: [showCivicBottomSheet](https://pub.dev/documentation/civic_ui/latest/civic_ui/showCivicBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
