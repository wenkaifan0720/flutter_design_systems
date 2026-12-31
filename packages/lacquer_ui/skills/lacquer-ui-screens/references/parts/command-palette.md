# Command palette: `LacquerCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`LacquerMenuBar`](menu-bar.md) for showing which commands there are.
- [`LacquerSearchField`](search-field.md) for finding an item in a list.

## How it is made

`LacquerCommandPalette(…)`

- `required List<LacquerCommand> commands`: The commands to search in.
- `ValueChanged<LacquerCommand>? onSelected`: Called with the command the user chose, after its own `LacquerCommand.onPressed`.
- `String? hintText`: Shown while the field is empty; "Search" in the app's language when null.
- `Widget? empty`: Shown when nothing matches; "No results" in the app's language when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`LacquerCommand(…)`: A command of a `LacquerCommandPalette`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it is listed below.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The keyboard shortcut to show, such as "⌘N".
- `List<String> keywords = const []`: Other words that find it too.

Used with it: [`LacquerButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () => showLacquerCommandPalette(
          context,
          commands: [
            LacquerCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            LacquerCommand(
              label: Text('Reset note'),
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
