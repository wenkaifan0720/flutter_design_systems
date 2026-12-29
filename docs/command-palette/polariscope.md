# Command palette in Polariscope

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/polariscope.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/polariscope.md) for finding an item in a list.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Find a note command

The palette slides in on a raised plate; typing filters the commands, arrows move through them, and Enter runs one after the palette closes.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButton(
        onPressed: () => showPolariscopeCommandPalette(
          context,
          commands: [
            PolariscopeCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PolariscopeCommand(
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
  const PolariscopeApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `commands`: The commands: each a `PolariscopeCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `hintText`: The field's hint.

API: [showPolariscopeCommandPalette](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/showPolariscopeCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
