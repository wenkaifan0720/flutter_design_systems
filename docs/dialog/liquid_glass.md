# Dialog in Liquid Glass

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/liquid_glass.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/liquid_glass.md) to say that something is done.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read draft details

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => GlassButton(
    tint: GlassScope.accentOf(context),
    onPressed: () => showGlassAlert(
      context,
      title: 'Draft details',
      message: 'Only visible to you until you publish.',
      actions: [GlassAlertAction(label: 'Done', onPressed: () {})],
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The title of the alert.
- `message`: A text below the title.
- `actions`: The buttons. Each closes the alert and then does what it does.
- `GlassAlertAction`: An answer: its label, what it does, and whether it destroys something.
- `GlassConfirmationDialog`: A question with a few answers beside the button that asks it.

API: [showGlassAlert](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/showGlassAlert.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
