# Command palette: `showSpectrumCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`SpectrumMenuBar`](menu-bar.md) for showing which commands there are.
- [`SpectrumSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showSpectrumCommandPalette(context, …)` gives `Future<void>`: Opens a `SpectrumCommandPalette` over the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<SpectrumCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`SpectrumCommand(…)`: A command of a `SpectrumCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the command is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `String? group`: The heading above it, shared by the commands of a group.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keyboard shortcut to show at the end.

Used with it: [`SpectrumButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumButton(
        onPressed: () => showSpectrumCommandPalette(
          context,
          commands: [
            SpectrumCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            SpectrumCommand(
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
