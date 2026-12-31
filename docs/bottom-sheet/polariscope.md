# Bottom sheet in Polariscope

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/polariscope.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/polariscope.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/polariscope.md) for a question that has to be answered.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read a delivery note

The plate slides up and runs past the screen's bottom edge; drag the grip, press Escape or the close key to put it away.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeButton(
    onPressed: () => showPolariscopeBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `footer`: The buttons at the bottom of the sheet.
- `snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `barrierDismissible`: Whether a press outside closes the sheet.
- `maxWidth`: The largest width of the sheet, on a wide screen.

API: [showPolariscopeBottomSheet](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/showPolariscopeBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
