# App bar: `FrostedAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`FrostedButtonGroup`](toolbar.md) for the tools that work on the content.
- [`FrostedMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`FrostedSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`FrostedAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? caption`: The quiet line over a root's title: the month, the day.
- `Widget? leading`: Replaces the route's own exit; leave null.
- `String? backLabel`: Where back goes, as the crumb and the back button name it (Home, Spending).
- `List<Widget> actions = const []`: Widgets at the action end of the bar.
- `Key? bellKey`: The walkthrough keys set on the account's bell and avatar where the bar draws them.
- `Key? avatarKey`: A key for the avatar.

`FrostedAppBar.greeting(…)`: Home's greeting: `title` is the greeting ("Good evening, Maren"), `subtitle` the day over it ("Wednesday, October 28"). Also takes `Widget? subtitle`. Without `caption`, `leading`, `backLabel`.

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
