# Floating action button: `HyperFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`HyperButton`](button.md) for every other action.
- [`HyperSliverAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`HyperFloatingActionButton(…)`

- `required Widget icon`: The icon.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? label`: The label beside the icon.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Has to be true: `semanticLabel != null || label != null`.

## Its pieces

`HyperIcon(icon, …)`: Shows a `HyperIconData` in the size and colour of the `IconTheme`.

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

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
```
