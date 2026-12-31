# Command palette: `ClayCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`ClayMenuBar`](menu-bar.md) for showing which commands there are.
- [`ClaySearchField`](search-field.md) for finding an item in a list.

## How it is made

`ClayCommandPalette(…)`

- `required List<ClayCommand> commands`: The commands, in order.
- `ValueChanged<ClayCommand>? onSelected`: Called with the command the user chose, after its `ClayCommand.onPressed`.
- `String? hintText`: Shown while the search field is empty; null says "Search" in the user's language.
- `String? emptyText`: The text of the list when nothing matches; null says "No results" in the user's language.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ClayCommand(…)`: A command of a `ClayCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it is listed under.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘N".
- `List<String> keywords = const []`: Other words that find it too.

Used with it: [`ClayButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButton(
        child: Text('Commands'),
        onPressed: () => showClayCommandPalette(
          context,
          commands: [
            ClayCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            ClayCommand(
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
