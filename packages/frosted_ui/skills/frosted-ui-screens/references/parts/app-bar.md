# App bar: `FrostedAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`FrostedButtonGroup`](toolbar.md) for the tools that work on the content.
- [`FrostedMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`FrostedSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`FrostedAppBar(…)`

- `Widget? title`: The title of the page.
- `Widget? caption`: The text above the title on a first page, such as the month.
- `Widget? leading`: Replaces the back or close button of the route.
- `String? backLabel`: The page to which the back button goes, as "Home".
- `List<Widget> actions = const []`: The buttons of the page, before the bell and the avatar: two at most.
- `Key? bellKey`: The key of the bell.
- `Key? avatarKey`: The key of the avatar.

`FrostedAppBar.greeting(…)`: A greeting for the start page, with a `subtitle` above it, such as the day. Also takes `Widget? subtitle`. Needs `title`. Without `caption`, `leading`, `backLabel`.

Used with it: [`FrostedButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      FrostedAppBar(
        title: Text('Notes'),
        actions: [
          FrostedButton(
            onPressed: () => setState(() => saved = true),
            child: Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
