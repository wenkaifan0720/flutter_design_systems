# Command palette: `showGlassCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`GlassMenuBar`](menu-bar.md) for showing which commands there are.
- [`GlassSearchField`](search-field.md) for finding an item in a list.

## How it is made

`showGlassCommandPalette(context, …)` gives `Future<void>`: Lays a `GlassCommandPalette` of `commands` over the page, dimmed, under the top bar's row, with the keyboard in its field.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<GlassCommand> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.
- `String? emptyText`: The text when nothing is found.
- `String? semanticLabel`: The name of the palette for a screen reader.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`
- `Brightness? brightness`: `brightness` is light or dark glass; the platform's when null.

## Its pieces

`GlassCommand(…)`: One command of a `GlassCommandPalette`.

- `required String label`: What it says, and what a screen reader says.
- `Widget? icon`: Comes before the `label`.
- `SingleActivator? shortcut`: The keys that do it too, shown at the end of its row as the system writes them (⇧⌘N on a Mac, Ctrl Shift N on Windows), and told to a screen reader.
- `List<String> keywords = const []`: Other words it is found by.
- `String? section`: The heading it stands under, together with all that have the same one ("Go to").
- `required VoidCallback? onPressed`: Called when it is chosen.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red.

Used with it: [`GlassButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassButton(
        onPressed: () => showGlassCommandPalette(
          context,
          commands: [
            GlassCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            GlassCommand(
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
