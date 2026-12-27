# Floating action button in Nothing OS

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/nothing.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/nothing.md) for an action on the page itself, such as saving it.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Create a note

This is the main action of the page: black on a light page, white on a dark one.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
            child: NothingFloatingActionButton(
              icon: const NothingIcon(NothingIcons.add),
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
  const NothingApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon on the button.
- `onPressed`: Called when the button is pressed. Null disables it.
- `semanticLabel`: The name of the action for a screen reader, when there is no label.
- `label`: The text beside the icon.
- `accent`: Whether the button has the accent colour instead of black, or white on a dark page.

API: [NothingFloatingActionButton](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingFloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
