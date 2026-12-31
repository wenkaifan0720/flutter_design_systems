# Command palette: `showCivicCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`CivicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showCivicCommandPalette(…)` gives `Future<void>`: Opens a dialog that finds a page or an action of the app by its name.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<RawCommand> commands`: The commands to search.
- `String? labelText`: The label of the search field.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`RawCommand(…)`: A command in a palette.

- `required String label`: Its text, which the palette searches.
- `VoidCallback? onPressed`: Called when it is selected.
- `String? group`: The heading it is listed under; null for none.
- `List<String> keywords = const []`: More words that find it.
- `String? shortcut`: Its keyboard shortcut as text, such as "⌘S".
- `bool enabled = true`: Whether it can be selected.
- `Object? data`: Anything else your builder needs to draw it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.

Used with it: [`CivicButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:civic_ui/civic_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  String status = 'Draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicButton.secondary(
        expand: false,
        onPressed: () => showCivicCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Reviewed'),
            ),
            RawCommand(
              label: 'Reset note',
              group: 'Note',
              onPressed: () => setState(() => status = 'Draft'),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      Text('Note: $status'),
    ],
  );
}
```
