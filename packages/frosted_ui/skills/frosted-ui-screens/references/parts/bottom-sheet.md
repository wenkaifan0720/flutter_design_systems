# Bottom sheet: `FrostedBottomSheet`

A bottom sheet gives a short task or a few details their own surface while keeping the current page in place.

## How it is made

`FrostedBottomSheet(…)`

- `required Widget child`: Details shown below the heading.
- `Widget? title`: Heading inside the sheet.
- `List<Widget> actions = const []`: The acts at its foot.
- `VoidCallback? onClose`: Handles the close button.

Used with it: [`FrostedButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => showFrostedBottomSheet<void>(
      context,
      builder: (sheetContext) => FrostedBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
    child: Text('Delivery note'),
  );
}
```
