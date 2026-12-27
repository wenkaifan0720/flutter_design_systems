# Bottom sheet in HyperOS

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/hyper.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hyper.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hyper.md) for a question that has to be answered.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read a delivery note

Drag the sheet down, press Escape or tap outside it to close it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => HyperButton(
    onPressed: () => showHyperBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) =>
          const HyperCard(child: Text('Leave the parcel at the side door.')),
    ),
    child: const Text('Delivery note'),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The heading, with a close button beside it.
- `snapSizes`: The heights the sheet stops at, as fractions of the screen's height.
- `barrierDismissible`: Whether a tap outside closes the sheet.
- `maxWidth`: The largest width on a wide screen.
- `actions`: Buttons at the bottom of the sheet.
- `style`: The levers for this sheet: `corners` is how round its upper corners are.

API: [showHyperBottomSheet](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/showHyperBottomSheet.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Delivery note and press Enter. Try Escape, then reopen the sheet and use its close action.
- **Screen readers.** Read from the sheet heading through the note and the dismiss action.
- **Direction and type.** Try larger type on the phone. On wider screens some looks present the same details on a centred surface.
