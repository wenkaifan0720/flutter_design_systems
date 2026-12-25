# Dialog in Cyberdeck

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/cyberdeck.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/cyberdeck.md) to say that something is done.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
