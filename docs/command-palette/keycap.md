# Command palette in Keycap

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/keycap.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/keycap.md) for finding an item in a list.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Find a note command

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapButton(
        onPressed: () => showKeycapCommandPalette(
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

void main() => runApp(
  const KeycapApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: What can be run.
- `hintText`: What the empty field says; the kit's "Search" when null.

API: [KeycapCommandPalette](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
