# App bar: `OneAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`OneToolbar`](toolbar.md) for the tools that work on the content.
- [`OneMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`OneSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`OneAppBar(…)`

- `Widget? title`: The title.
- `Widget? leading`: What is before the title, in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button where one can go back.
- `bool isOverPage = false`: Whether the page has scrolled below it.
- `double? maxWidth`: The largest width of the page's content: the title and the buttons are at its sides.

Used with it: [`OneIcon`](page.md), [`OneIconButton`](icon-button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneAppBar(
        title: const Text('Notes'),
        actions: [
          OneIconButton(
            icon: const OneIcon(OneIcons.check),
            semanticLabel: 'Save',
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
