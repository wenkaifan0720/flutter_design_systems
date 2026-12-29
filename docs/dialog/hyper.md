# Dialog in HyperOS

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hyper.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hyper.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hyper.md) to say that something is done.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read draft details

Escape closes the dialog, and the focus returns to the button that opened it. `HyperDialog.style` has the feel: `corners` is how round it is, `lift` how strong its shadow is, and `glass` changes it over a picture.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => HyperButton.primary(
    onPressed: () => showHyperDialog<void>(
      context: context,
      builder: (dialogContext) => HyperDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          HyperButton.primary(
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
  const HyperApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the dialog, usually a `HyperDialog` with a title, content and actions.
- `barrierDismissible`: Whether a tap outside closes the dialog. By default it does, unless `isAlert` is true.
- `isAlert`: Whether the dialog needs an answer before you can go on.
- `semanticLabel`: The name of the dialog, for a screen reader.

API: [showHyperDialog](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/showHyperDialog.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
