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

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
