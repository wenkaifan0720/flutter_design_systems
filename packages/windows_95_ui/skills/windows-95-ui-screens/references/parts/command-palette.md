# Command palette: `showWin95CommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`Win95MenuBar`](menu-bar.md) for showing which commands there are.
- [`Win95SearchField`](search-field.md) for finding an item in a list.

## How it is made

`showWin95CommandPalette(context, …)` gives `Future<void>`: Opens a `Win95CommandPalette` over the app and does what is chosen.

- `BuildContext context`: A context inside the app, below its navigator.
- `required List<Win95Command> commands`: The commands to search.
- `String? hintText`: The hint in the empty search field.

## Its pieces

`Win95Command(…)`: Something that a `Win95CommandPalette` finds.

- `required String label`: What it is called.
- `required VoidCallback? onPressed`: Does it.
- `Widget? icon`: A picture before the label, 16 pixels wide and high.
- `String? group`: The heading it stands under.
- `List<String> keywords = const []`: Other words that find it.
- `String? shortcut`: The keys that do the same, such as "⌘N".

Used with it: [`Win95Button`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Button(
        onPressed: () => showWin95CommandPalette(
          context,
          commands: [
            Win95Command(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            Win95Command(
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
