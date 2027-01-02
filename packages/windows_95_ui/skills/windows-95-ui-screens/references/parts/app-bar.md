# App bar: `Win95AppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`Win95Toolbar`](toolbar.md) for the tools that work on the content.
- [`Win95MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`Win95SectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`Win95AppBar(…)`

- `required Widget title`: The title of the page.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `Widget? leading`: Something before the title, instead of the back button.
- `List<Widget> actions = const []`: Buttons at the end, usually `Win95IconButton`s.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when there is a page to go back to.

Used with it: [`Win95Button`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95AppBar(
        title: const Text('Notes'),
        actions: [
          Win95Button(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
