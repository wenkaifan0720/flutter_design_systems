# Dialog in Streamline

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/streamline.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/streamline.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/streamline.md) to say that something is done.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read draft details

The dialog stands on an enamel plate in a chrome frame; Escape closes it and focus returns to the key that opened it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton.primary(
    onPressed: () => showStreamlineDialog<void>(
      context: context,
      builder: (dialogContext) => StreamlineDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StreamlineButton.primary(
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
  const StreamlineApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the dialog: usually a `StreamlineDialog` with a title, content and actions.
- `barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `isAlert`: Whether it is an alert a person must answer.
- `semanticLabel`: Names the dialog for a screen reader.

API: [showStreamlineDialog](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineDialog.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
