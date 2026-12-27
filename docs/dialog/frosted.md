# Dialog in Frosted Glass

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/frosted.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/frosted.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/frosted.md) to say that something is done.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Read draft details

```dart
import 'package:frosted_ui/frosted_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => FrostedDialog.show(
      context,
      title: 'Draft details',
      message: 'Only visible to you until you publish',
      confirmLabel: 'Done',
    ),
    child: Text('View draft details'),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that identifies the dialog.
- `message`: Text below the heading.
- `content`: Places a widget in the body.
- `confirmLabel`: Label for the confirming action.
- `cancelLabel`: Adds a separate cancel action.
- `isDestructiveAction`: Applies the destructive treatment to confirmation.

API: [FrostedDialog](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
