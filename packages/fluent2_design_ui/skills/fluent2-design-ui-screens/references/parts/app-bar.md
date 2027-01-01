# App bar: `Fluent2AppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`Fluent2Toolbar`](toolbar.md) for the tools that work on the content.
- [`Fluent2SectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`Fluent2AppBar(…)`

- `Widget? title`: The title.
- `Widget? caption`: A small line above the title, only on the first page of a destination.
- `Widget? leading`: Replaces the back or close button, which appears by itself.
- `String? backLabel`: The name of the page that back goes to, for the back button.
- `List<Widget> actions = const []`: Buttons at the end, at most three, usually `Fluent2IconButton`s.
- `Key? bellKey`: The key of the notifications button, for tests and tours.
- `Key? avatarKey`: The key of the account's avatar, for tests and tours.

Used with it: [`Fluent2Button`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2AppBar(
        title: Text('Notes'),
        actions: [
          Fluent2Button(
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
