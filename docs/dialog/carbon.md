# Dialog in IBM Carbon

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/carbon.md) to say that something is done.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read draft details

```dart
import 'package:carbon_ui/carbon_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton.primary(
    onPressed: () => showCarbonDialog<void>(
      context: context,
      builder: (dialogContext) => CarbonDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CarbonButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `label`: A small text above the title, such as the name of the item.
- `content`: The content; it scrolls when it is too high.
- `actions`: The buttons at the bottom, the main action last.
- `size`: How wide it is.
- `onClose`: Called by the close button; null closes the dialog.
- `showClose`: Whether it has a close button.
- `style`: Its style, over `CarbonThemeData.dialogStyle`.

API: [CarbonDialog](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
