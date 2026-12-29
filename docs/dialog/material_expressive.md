# Dialog in Material 3 Expressive

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material_expressive.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material_expressive.md) to say that something is done.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read draft details

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('View draft details'),
    onPressed: () => showExpressiveDialog<void>(
      context: context,
      builder: (_) => const ExpressiveDialog(
        title: Text('Draft details'),
        text: Text('Only visible to you until you publish'),
        actions: [ExpressiveDialogAction(Text('Done'))],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that names the decision.
- `text`: Plain body text, as an alternative to the content widget.
- `actions`: ExpressiveDialogAction entries with labels and results.
- `style`: Overrides the component’s themed appearance.
- `content`: Supplies a body widget in place of plain text.
- `icon`: Adds an icon to the component.

API: [ExpressiveDialog](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
