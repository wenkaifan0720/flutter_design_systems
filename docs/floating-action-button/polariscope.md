# Floating action button in Polariscope

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/polariscope.md) for an action on the page itself, such as saving it.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Create a note

A thick disc of plastic with the key ink printed on it: a press loads it at the point of touch.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
            child: PolariscopeFloatingActionButton(
              icon: const PolariscopeIcon(PolariscopeIcons.plus),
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
  const PolariscopeApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The glyph on the key.
- `onPressed`: Called when the key is pressed; null turns it off.
- `semanticLabel`: Names the action for a screen reader, when there is no label.
- `label`: Words beside the glyph: the extended key.

API: [PolariscopeFloatingActionButton](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeFloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
