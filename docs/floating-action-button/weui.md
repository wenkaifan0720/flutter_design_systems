# Floating action button in WeUI

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/weui.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/weui.md) for an action on the page itself, such as saving it.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Create a note

This is the main action of the page.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
              child: WeFloatingActionButton(
                icon: const WeIcon(WeIcons.add),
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
  const WeApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon.
- `onPressed`: Called when pressed; null disables it.
- `semanticLabel`: The name for a screen reader; the `label` when null.
- `label`: A text beside the icon.
- `accent`: Whether it is green, for the most important action.

API: [WeFloatingActionButton](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeFloatingActionButton-class.html)

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
