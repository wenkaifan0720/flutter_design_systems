# Dialog in Neumorphism

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/neumorphism.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/neumorphism.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/neumorphism.md) to say that something is done.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Read draft details

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showNeumorphicDialog(
      context,
      builder: (context) => NeumorphicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          NeumorphicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The title, usually a `Text`.
- `message`: The text below the title.
- `actions`: The buttons, the main one last.
- `content`: Widgets below the message, such as a field.
- `mark`: An icon or a picture above the title.

API: [NeumorphicDialog](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
