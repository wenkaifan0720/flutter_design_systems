# Command palette: `showHyperCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`HyperMenuBar`](menu-bar.md) for showing which commands there are.
- [`HyperSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showHyperCommandPalette(context, …)` gives `Future<void>`: Opens a `HyperCommandPalette` above the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<HyperCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`HyperCommand(…)`: An action of a `HyperCommandPalette`.

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: The icon before its label.
- `String? group`: The title of the group it is in.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: Its keyboard shortcut, shown at the end of the row.

Used with it: [`HyperButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton(
        onPressed: () => showHyperCommandPalette(
          context,
          commands: [
            HyperCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            HyperCommand(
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
