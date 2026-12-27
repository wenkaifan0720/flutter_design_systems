# Floating action button in Backlit

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/backlit.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/backlit.md) for an action on the page itself, such as saving it.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Create a note

It glows, as the main action of a page.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: BacklitFloatingActionButton(
                icon: const BacklitIcon(BacklitIcons.add),
                label: const Text('Add note'),
                onPressed: () => setState(() => notes++),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon on the button.
- `onPressed`: Called when it is pressed; null turns it off.
- `semanticLabel`: Names the action for a screen reader, when there is no label.
- `label`: Words beside the icon.

API: [BacklitFloatingActionButton](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitFloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
