# Dialog in Civic

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/civic.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/civic.md) to say that something is done.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read draft details

```dart
import 'package:civic_ui/civic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => CivicButton(
    child: const Text('View draft details'),
    onPressed: () => showCivicDialog<void>(
      context: context,
      builder: (dialogContext) => CivicDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CivicButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that names the dialog.
- `content`: Widget beneath the heading.
- `actions`: Buttons below the message.
- `style`: Overrides the component’s themed appearance.

API: [CivicDialog](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
