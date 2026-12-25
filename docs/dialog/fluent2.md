# Dialog in Fluent 2

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/fluent2.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/fluent2.md) to say that something is done.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read draft details

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () => showFluent2Dialog<void>(
      context,
      builder: (dialogContext) => Fluent2Dialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Done'),
          ),
        ],
      ),
    ),
    child: Text('View draft details'),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that names the dialog.
- `message`: Body text below the heading.
- `actions`: Widgets in the action row.
- `style`: Overrides the component’s themed appearance.
- `content`: Places custom content below the heading.

API: [Fluent2Dialog](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Dialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
