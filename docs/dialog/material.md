# Dialog in Material (Flutter)

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/material.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/material.md) to say that something is done.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Read draft details

```dart
import 'package:material_ui/material_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: DraftDetails())),
  ),
);
```

## Parameters

- `title`: The dialog's heading.
- `content`: The dialog's message.
- `actions`: The buttons along the bottom, usually TextButton widgets.
- `icon`: An icon above the title.
- `scrollable`: Whether the title and content scroll when they do not fit.

API: [AlertDialog](https://pub.dev/documentation/material_ui/latest/material_ui/AlertDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
