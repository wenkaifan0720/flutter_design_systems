# Dialog in Art Deco

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/lacquer.md) to say that something is done.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read draft details

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton.primary(
    onPressed: () => showLacquerDialog<void>(
      context: context,
      builder: (dialogContext) => LacquerDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          LacquerButton.primary(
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
  const LacquerApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Its question or name.
- `content`: What it says.
- `actions`: Its buttons, the main one last.
- `alignment`: Positions the dialog in the available space.
- `style`: Overrides, over `LacquerThemeData.dialogStyle`: the background colour fills the panel, the padding sits inside it, the text style sets the title.

API: [LacquerDialog](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
