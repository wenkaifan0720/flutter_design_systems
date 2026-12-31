# Command palette: `BrutalCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`BrutalMenuBar`](menu-bar.md) for showing which commands there are.
- [`BrutalSearchField`](search-field.md) for finding an item in a list.

## How it is made

`BrutalCommandPalette(…)`

- `required List<BrutalCommand> commands`: The commands.
- `ValueChanged<BrutalCommand>? onSelected`: Called with the chosen command; null calls its `onPressed`.
- `String? hintText`: The text in the empty field; null uses "Search" in the user's language.
- `String? emptyText`: The text when nothing matches; null uses "No results" in the user's language.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`BrutalCommand(…)`: A command of a `BrutalCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the command is chosen; null disables it.
- `String? group`: The heading under which it stands.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The shortcut shown at the end of the row.
- `List<String> keywords = const []`: Other words by which the command is found.

Used with it: [`BrutalButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});
  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      BrutalButton(
        child: Text('Commands'),
        onPressed: () => showBrutalCommandPalette(
          context,
          commands: [
            BrutalCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            BrutalCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
