# Floating action button: `SpectrumFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`SpectrumButton`](button.md) for every other action.
- [`SpectrumAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`SpectrumFloatingActionButton(…)`

- `required Widget icon`: The icon.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Widget? label`: A label after the icon; null for none.
- `String? semanticLabel`: The name for a screen reader; needed without a `label`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `semanticLabel != null || label != null`.

Used with it: [`SpectrumIcon`](page.md).

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
            child: SpectrumFloatingActionButton(
              icon: const SpectrumIcon(SpectrumIcons.add),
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
