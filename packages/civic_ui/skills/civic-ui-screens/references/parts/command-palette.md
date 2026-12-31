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
