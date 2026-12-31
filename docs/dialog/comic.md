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

- `title`: The title.
- `message`: A short text below the title.
- `actions`: The buttons, the main one last.
- `tone`: Its state, which adds an icon above the text; null for none.
- `style`: Its style, over `ComicComponentThemes.dialogStyle`.
- `content`: The content below the text, such as fields.
- `icon`: An icon in place of that of `tone`.

API: [ComicDialog](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
