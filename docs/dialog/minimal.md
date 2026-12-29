# Dialog in Minimal

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/minimal.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/minimal.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/minimal.md) to say that something is done.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Read draft details

```dart
import 'package:minimal_ui/minimal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('View draft details'),
    onPressed: () => showMinimalDialog<bool>(
      context,
      builder: (_) => const MinimalDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        confirmLabel: Text('Done'),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that names this route.
- `message`: Text explaining the decision.
- `confirmLabel`: Label on the confirming action.
- `cancelLabel`: Adds a second action that returns false.
- `destructive`: Applies the destructive treatment to the confirming action.
- `onConfirm`: Runs when the reader confirms.
- `onCancel`: Runs when the reader cancels.
- `autofocus`: Requests focus for an inline dialog. The raised dialog focuses the safe action.
- `elevated`: Controls the shadow below the dialog.
- `style`: Overrides the component’s themed appearance.

API: [MinimalDialog](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
