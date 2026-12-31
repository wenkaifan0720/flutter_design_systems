# Command palette: `showPolariscopeCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`PolariscopeMenuBar`](menu-bar.md) for showing which commands there are.
- [`PolariscopeSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showPolariscopeCommandPalette(context, …)` gives `Future<void>`: Opens a `PolariscopeCommandPalette` with `commands` over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<PolariscopeCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`PolariscopeCommand(…)`: A command of a `PolariscopeCommandPalette`.

- `required String label`: The label.
- `VoidCallback? onPressed`: Called when the command is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? group`: The heading it is listed under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keyboard shortcut to show at the end.

Used with it: [`PolariscopeButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeCommandPalette(
          context,
          commands: [
            PolariscopeCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PolariscopeCommand(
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
