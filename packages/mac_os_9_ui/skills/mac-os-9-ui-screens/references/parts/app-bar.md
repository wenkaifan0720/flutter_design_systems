# App bar: `MacOs9AppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`MacOs9Toolbar`](toolbar.md) for the tools that work on the content.
- [`MacOs9MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`MacOs9SectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`MacOs9AppBar(…)`

- `required Widget title`: The title of the page.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `Widget? leading`: Something before the title, instead of the back button.
- `List<Widget> actions = const []`: Buttons at the end, usually `MacOs9IconButton`s.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when there is a page to go back to.

Used with it: [`MacOs9Button`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9AppBar(
        title: const Text('Notes'),
        actions: [
          MacOs9Button(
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
