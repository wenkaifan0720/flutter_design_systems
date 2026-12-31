# Command palette: `CarbonCommandPalette`

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [`CarbonMenuBar`](menu-bar.md) for showing which commands there are.
- [`CarbonSearchField`](search-field.md) for finding an item in a list.

## How it is made

`CarbonCommandPalette(…)`

- `required List<CarbonCommand> commands`: The commands to search in.
- `ValueChanged<CarbonCommand>? onSelected`: Called with the command that is chosen, after its own `CarbonCommand.onPressed`.
- `String? hintText`: Shown while the field is empty; "Search" when null.
- `String? emptyText`: Shown when nothing is found; "No results" when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `CarbonStyle? fieldStyle`: The style of the field, over `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.

## Its pieces

`CarbonCommand(…)`: A command of a `CarbonCommandPalette`.

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `String? group`: The heading it is listed below.
- `Widget? icon`: An icon before the label.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘N".
- `List<String> keywords = const []`: Other words that find it.

Used with it: [`CarbonButton`](button.md).

## Find a note command

Open Commands and type Review. Run Review note, and the note is marked as reviewed. Reset note makes it a draft again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonButton(
        onPressed: () => showCarbonCommandPalette(
          context,
          commands: [
            CarbonCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            CarbonCommand(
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
