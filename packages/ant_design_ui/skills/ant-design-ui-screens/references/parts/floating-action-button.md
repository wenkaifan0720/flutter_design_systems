# Floating action button: `AntFloatButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`AntButton`](button.md) for every other action.
- [`AntNavBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`AntFloatButton(…)`

- `required Widget icon`: The icon.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? label`: A short text below the icon.
- `bool primary = false`: Whether it has the main colour, as it always has on a phone.
- `bool square = false`: Whether it is a rounded square.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `label != null || semanticLabel != null`.

## Its pieces

`AntIcon(icon, …)`: Shows an `AntIconData` in the size and colour of the `IconTheme`.

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
            child: AntFloatButton(
              primary: true,
              icon: const AntIcon(AntIcons.plusOutlined),
              semanticLabel: 'Add note',
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}
```
