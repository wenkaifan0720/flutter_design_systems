# Command palette: `showHologramCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`HologramMenuBar`](menu-bar.md) for showing which commands there are.
- [`HologramSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showHologramCommandPalette(context, …)` gives `Future<void>`: Opens a `HologramCommandPalette` with `commands` over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<HologramCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.
- `String? emptyText`: The text when nothing is found.

## Its pieces

`HologramCommand(…)`: A command in a `HologramCommandPalette`.

- `required String label`: The name.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it is listed under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The shortcut to show at the end of the row.
- `Widget? icon`: An icon before the name.

Used with it: [`HologramButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton(
        onPressed: () => showHologramCommandPalette(
          context,
          commands: [
            HologramCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            HologramCommand(
              label: 'Reset note',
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
