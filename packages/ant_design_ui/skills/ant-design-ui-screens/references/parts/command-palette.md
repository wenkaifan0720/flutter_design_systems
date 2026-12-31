# Command palette: `showAntCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`AntMenuBar`](menu-bar.md) for showing which commands there are.
- [`AntSearch`](search-field.md) for finding an item in a list.

## How it is made

`showAntCommandPalette(…)` gives `Future<void>`: Opens an `AntCommandPalette` over the page.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required List<AntCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`AntCommand(…)`: A command in an `AntCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the command is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? group`: The heading above it.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keyboard shortcut to show beside it on a desktop.

Used with it: [`AntButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        onPressed: () => showAntCommandPalette(
          context: context,
          commands: [
            AntCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            AntCommand(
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
