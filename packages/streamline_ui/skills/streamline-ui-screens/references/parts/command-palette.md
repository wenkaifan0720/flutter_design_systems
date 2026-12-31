# Command palette: `showStreamlineCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`StreamlineMenuBar`](menu-bar.md) for showing which commands there are.
- [`StreamlineSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showStreamlineCommandPalette(context, …)` gives `Future<void>`: Shows a `StreamlineCommandPalette` with `commands` near the top of the page.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<StreamlineCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`StreamlineCommand(…)`: A command in a `StreamlineCommandPalette`.

- `required String label`: Its text, which the search finds.
- `VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? icon`: An icon before the text.
- `String? group`: The heading it is listed under.
- `List<String> keywords = const []`: Other words the search finds it by.
- `String? shortcut`: A keyboard shortcut after the text.

Used with it: [`StreamlineButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineCommandPalette(
          context,
          commands: [
            StreamlineCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StreamlineCommand(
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
