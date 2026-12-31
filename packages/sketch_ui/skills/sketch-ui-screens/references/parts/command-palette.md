# Command palette: `SketchCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`SketchMenuBar`](menu-bar.md) for showing which commands there are.
- [`SketchSearchField`](search-field.md) for finding an item in a list.

## How it is made

`SketchCommandPalette(…)`

- `required List<SketchCommand> commands`: The commands, in order.
- `ValueChanged<SketchCommand>? onSelected`: Called with the command the user chose, after its `SketchCommand.onPressed`.
- `String? hintText`: Shown while the search field is empty; null says "Search" in the user's language.
- `String? emptyText`: The text of the list when nothing matches; null says "No results" in the user's language.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `SketchStyle? fieldStyle`: The style of the search field; it overrides `SketchThemeData.textFieldStyle`.

## Its pieces

`SketchCommand(…)`: A command of a `SketchCommandPalette`.

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it is listed under.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘N".
- `List<String> keywords = const []`: Other words that find it too.

Used with it: [`SketchButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(
        onPressed: () => showSketchCommandPalette(
          context,
          commands: [
            SketchCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            SketchCommand(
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
