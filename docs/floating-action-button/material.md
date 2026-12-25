# Floating action button in Material (Flutter)

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material.md) for an action on the page itself, such as saving it.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Create a note

```dart
import 'package:material_ui/material_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});
  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(notes == 1 ? '1 note' : '$notes notes'),
      ),
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Create a note',
      onPressed: () => setState(() => notes++),
      child: const Icon(Icons.add),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: CreateNote())),
  ),
);
```

## Parameters

- `onPressed`: Called on a tap; null disables the button.
- `child`: The icon, usually an Icon.
- `tooltip`: The hint shown on a long press or hover, and the accessible name.
- `heroTag`: The tag of its Hero; give each button on one screen its own.
- `backgroundColor`: The button's fill, over the theme's FloatingActionButtonThemeData.

API: [FloatingActionButton](https://pub.dev/documentation/material_ui/latest/material_ui/FloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
