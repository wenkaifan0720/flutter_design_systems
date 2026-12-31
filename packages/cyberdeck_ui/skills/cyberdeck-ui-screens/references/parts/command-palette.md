# Command palette: `CyberdeckCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`CyberdeckMenuBar`](menu-bar.md) for showing which commands there are.
- [`CyberdeckSearchField`](search-field.md) for finding an item in a list.

## How it is made

`CyberdeckCommandPalette(…)`

- `required List<RawCommand> commands`: The actions.
- `ValueChanged<RawCommand>? onSelected`: Called with the action that is chosen.
- `String? hintText`: Shown while the field is empty; null takes `RawWidgetsLocalizations.searchFieldLabel`, in the app's language.
- `double maxHeight = 320`: The largest height of the list.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? empty`: What is shown when nothing is found; null takes `RawWidgetsLocalizations.noResultsLabel`, in the app's language.

Used with it: [`CyberdeckButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckButton(
        onPressed: () => showCyberdeckCommandPalette(
          context: context,
          commands: [
            RawCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            RawCommand(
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
