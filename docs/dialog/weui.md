# Dialog in WeUI

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/weui.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/weui.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/weui.md) to say that something is done.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read draft details

Its buttons are the cells at its foot. Escape closes it, and the focus returns to the button that opened it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => WeButton.primary(
    onPressed: () => showWeDialog<void>(
      context: context,
      builder: (dialogContext) => WeDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          WeButton.primary(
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
  const WeApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `builder`: Builds the dialog: usually a `WeDialog` with a title, content and actions.
- `barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `isAlert`: Whether it is an alert a person must answer.
- `semanticLabel`: Names the dialog for a screen reader.

API: [showWeDialog](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/showWeDialog.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
