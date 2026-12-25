# Dialog in Comic

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/comic.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/comic.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/comic.md) to say that something is done.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read draft details

```dart
import 'package:comic_ui/comic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showComicDialog<void>(
      context,
      builder: (dialogContext) => ComicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          ComicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that names the dialog.
- `message`: Short body text.
- `actions`: Buttons at the foot of the panel.
- `tone`: Selects the panel’s tone.
- `style`: Overrides the component’s themed appearance.
- `content`: Adds widgets below the message.
- `icon`: Adds an icon to the component.

API: [ComicDialog](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
