# Floating action button in HyperOS

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hyper.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hyper.md) for an action on the page itself, such as saving it.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Create a note

This is the main action of the page, so it has the accent. Beside a phone's floating bar in a `HyperScaffold` it is glass, as the bar is.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: SizedBox(
      height: 184,
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Text('Notes: $notes'),
          ),
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: HyperFloatingActionButton(
              icon: const HyperIcon(HyperIcons.add),
              label: const Text('Add note'),
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon on the button.
- `onPressed`: Called when the button is pressed. Null disables it.
- `semanticLabel`: The name of the action for a screen reader, when there is no label.
- `label`: The text beside the icon.
- `style`: The feel for this button: `accent` is its colour, `lift` how strong its shadow is, `corners` how round it is, and `give: HyperGive.none` keeps it still under a finger.

API: [HyperFloatingActionButton](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperFloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
