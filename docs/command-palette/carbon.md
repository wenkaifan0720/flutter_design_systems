# Command palette in IBM Carbon

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/carbon.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md) for finding an item in a list.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Find a note command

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands to search in.
- `onSelected`: Called with the command that is chosen, after its own `CarbonCommand.onPressed`.
- `hintText`: Shown while the field is empty; "Search" when null.
- `emptyText`: Shown when nothing is found; "No results" when null.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: The style of the panel and its commands, over `CarbonThemeData.commandPaletteStyle`.
- `fieldStyle`: The style of the field, over `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.

API: [CarbonCommandPalette](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
