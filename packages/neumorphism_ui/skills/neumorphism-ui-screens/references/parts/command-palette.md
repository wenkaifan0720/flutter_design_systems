# Command palette: `NeumorphicCommand`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`NeumorphicMenuBar`](menu-bar.md) for showing which commands there are.
- [`NeumorphicSearchField`](search-field.md) for finding an item in a list.

## How it is made

`NeumorphicCommand(…)`

- `required List<RawCommand> commands`: The commands, in order.
- `ValueChanged<RawCommand>? onRun`: Called with the chosen command, after its own `onRun`.
- `String? hintText`: Shown while the search field is empty; null says "Search" in the user's language.
- `double maxHeight = 360`: The largest height of the list, before it scrolls.
- `bool autofocus = false`: Whether the search field takes the focus when it first appears.
- `FocusNode? focusNode`: The focus node of the search field; null creates one.

Has to be true: `maxHeight > 0`.

## Its pieces

`RawCommand(…)`: A command in a palette.

- `required String label`: Its text, which the palette searches.
- `VoidCallback? onPressed`: Called when it is selected.
- `String? group`: The heading it is listed under; null for none.
- `List<String> keywords = const []`: More words that find it.
- `String? shortcut`: Its keyboard shortcut as text, such as "⌘S".
- `bool enabled = true`: Whether it can be selected.
- `Object? data`: Anything else your builder needs to draw it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.

Used with it: [`NeumorphicButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton(
        child: Text('Commands'),
        onPressed: () => showNeumorphicCommand(
          context,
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
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}
```
