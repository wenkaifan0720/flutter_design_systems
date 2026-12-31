# Command palette: `GlossCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`GlossMenuBar`](menu-bar.md) for showing which commands there are.
- [`GlossSearchField`](search-field.md) for finding an item in a list.

## How it is made

`GlossCommandPalette(…)`

- `required List<GlossCommand> commands`: The commands.
- `ValueChanged<GlossCommand>? onSelected`: Called with the command chosen, in place of its own onPressed.
- `String? hintText`: Shown while the field is empty; the platform's word for search when null.
- `String? emptyText`: The text when nothing matches; "No results" in the app's language when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`GlossCommand(…)`: One command of a `GlossCommandPalette`.

- `required Widget label`: What it says.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `required VoidCallback? onPressed`: Runs it; null disables it.
- `String? group`: The heading it is listed under.
- `Widget? icon`: An icon; an `Icon` takes the row's size and colour.
- `String? shortcut`: Its keyboard shortcut.
- `List<String> keywords = const []`: Other words it is found by.

Used with it: [`GlossButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton(
        child: Text('Commands'),
        onPressed: () => showGlossCommandPalette(
          context,
          commands: [
            GlossCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            GlossCommand(
              label: Text('Reset note'),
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
