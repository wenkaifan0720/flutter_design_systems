# Dialog in Cyberpunk

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cyberdeck.md) to say that something is done.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read draft details

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton.primary(
    onPressed: () => showCyberdeckDialog<void>(
      context: context,
      builder: (dialogContext) => CyberdeckDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CyberdeckButton.primary(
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
  const CyberdeckApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: What the dialog asks or says.
- `content`: More: a sentence, a field.
- `actions`: Its buttons, the main one last.
- `isDestructiveAction`: Whether it confirms a loss: the hazard band and the line in the error colour.
- `style`: Overrides, over `CyberdeckThemeData.dialogStyle`.

API: [CyberdeckDialog](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
