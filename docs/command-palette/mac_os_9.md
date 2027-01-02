# Command palette in Mac OS 9

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/mac_os_9.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/mac_os_9.md) for finding an item in a list.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Find a note command

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        onPressed: () => showMacOs9CommandPalette(
          context,
          commands: [
            MacOs9Command(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            MacOs9Command(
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
  const MacOs9App(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands to search.
- `hintText`: The hint in the empty search field.

API: [showMacOs9CommandPalette](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/showMacOs9CommandPalette.html)

## Parameters of MacOs9Command

- `label`: What it is called.
- `onPressed`: Does it.
- `icon`: A picture before the label, 16 pixels wide and high.
- `group`: The heading it stands under.
- `keywords`: Other words that find it.
- `shortcut`: The keys that do the same, such as "⌘N".

API: [MacOs9Command](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Command-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
