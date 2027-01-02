# Command palette in Windows 95

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/windows_95.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/windows_95.md) for finding an item in a list.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Find a note command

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

void main() => runApp(
  const Win95App(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands to search.
- `hintText`: The hint in the empty search field.

API: [showWin95CommandPalette](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/showWin95CommandPalette.html)

## Parameters of Win95Command

- `label`: What it is called.
- `onPressed`: Does it.
- `icon`: A picture before the label, 16 pixels wide and high.
- `group`: The heading it stands under.
- `keywords`: Other words that find it.
- `shortcut`: The keys that do the same, such as "⌘N".

API: [Win95Command](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Command-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
