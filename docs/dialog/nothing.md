# Dialog in Nothing OS

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/nothing.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/nothing.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/nothing.md) to say that something is done.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read draft details

Escape closes the dialog, and the focus returns to the button that opened it. Two `NothingButton.soft(wide: true)` stand under each other, for a question with two equal answers. A text field in a dialog is a line under its words.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => NothingButton.primary(
    onPressed: () => showNothingDialog<void>(
      context: context,
      builder: (dialogContext) => NothingDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          NothingButton.primary(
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
  const NothingApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the dialog, usually a `NothingDialog` with a title, content and actions.
- `barrierDismissible`: Whether a tap outside closes the dialog. By default it does, unless `isAlert` is true.
- `isAlert`: Whether the dialog needs an answer before you can go on.
- `semanticLabel`: The name of the dialog, for a screen reader.

API: [showNothingDialog](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/showNothingDialog.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
