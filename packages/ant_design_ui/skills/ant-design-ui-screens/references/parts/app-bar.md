# App bar: `AntNavBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`AntToolbar`](toolbar.md) for the tools that work on the content.
- [`AntMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`AntDivider`](section-header.md) for the name of one part of a page.

## How it is made

`AntNavBar(…)`

- `Widget? title`: The title of the page.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: What is before the title, instead of the back button.
- `List<Widget> actions = const []`: The actions at the end, usually `AntNavBarAction`s.
- `bool automaticallyImplyLeading = true`: Whether it has a back button when the page can go back.
- `Widget? backLabel`: A text beside the back button.
- `bool line = false`: Whether there is a line below it.

Used with it: [`AntButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntNavBar(
        title: const Text('Notes'),
        actions: [
          AntButton(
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
