# Floating action button: `StreamlineFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`StreamlineButton`](button.md) for every other action.
- [`StreamlineAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`StreamlineFloatingActionButton(…)`

- `required Widget icon`: The icon.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `Widget? label`: A label beside the icon, which makes the button wide.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `semanticLabel != null || label != null`.

Used with it: [`StreamlineIcon`](instruments.md).

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
            child: StreamlineFloatingActionButton(
              icon: const StreamlineIcon(StreamlineIcons.plus),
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
