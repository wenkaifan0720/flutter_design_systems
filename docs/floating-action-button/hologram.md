# Floating action button in Hologram

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hologram.md) for an action on the page itself, such as saving it.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Create a note

`HologramScaffold.action` floats it at the bottom end on a phone and moves it to the head of the rail on wider windows.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(notes == 1 ? '1 note' : '$notes notes'),
        ),
      ),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: HologramFloatingButton(
          icon: const Icon(LucideIcons.plus),
          semanticLabel: 'Create a note',
          onPressed: () => setState(() => notes++),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: Its glyph.
- `semanticLabel`: What a screen reader hears for a glyph alone.
- `onPressed`: Called on a press; null turns it off.
- `label`: Its words beside the glyph, with `HologramFloatingButton.extended`.
- `style`: Overrides, over `HologramThemeData.fabStyle`.

API: [HologramFloatingButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramFloatingButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the creation action and activate it. Focus stays on the button for the next note.
- **Screen readers.** The plus has the name “Add note”. The count is separate text at the start of the view.
- **Direction and type.** The button sits at the lower right in LTR and the lower left in RTL. Try larger type to see the space around its label.
