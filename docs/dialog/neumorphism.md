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

- `title`: Heading that identifies the dialog.
- `message`: Text below the heading.
- `actions`: Actions below the message.
- `content`: Additional widgets inside the raised surface.
- `mark`: Illustration above the title.

API: [NeumorphicDialog](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
