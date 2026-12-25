# Floating action button in Fluent 2

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) for an action on the page itself, such as saving it.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Create a note

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
            child: Fluent2FloatingActionButton(
              icon: Icon(Fluent2Icons.add),
              label: Text('Add note'),
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: Symbol on the floating action.
- `label`: Text beside the plus.
- `onPressed`: Creates a note and updates the count.

API: [Fluent2FloatingActionButton](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2FloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
