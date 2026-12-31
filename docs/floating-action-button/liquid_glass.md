# Floating action button in Liquid Glass

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) for every other action.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/liquid_glass.md) for an action on the page itself, such as saving it.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Create a note

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  String made = 'No notes yet';

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: Stack(
      children: [
        Align(alignment: Alignment.topCenter, child: Text(made)),
        PositionedDirectional(
          end: 16,
          bottom: 16,
          child: GlassFab(
            icon: const Icon(CupertinoIcons.add),
            semanticLabel: 'Create',
            actions: [
              GlassFabAction(
                icon: const Icon(CupertinoIcons.doc_text),
                label: 'Note',
                onPressed: () => setState(() => made = 'Note created'),
              ),
              GlassFabAction(
                icon: const Icon(CupertinoIcons.checkmark_square),
                label: 'Checklist',
                onPressed: () => setState(() => made = 'Checklist created'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CreateNote()),
  ),
);
```

## Parameters

- `icon`: The icon on the button.
- `semanticLabel`: What a screen reader says for the button.
- `actions`: The actions it opens, the nearest first.
- `openIcon`: The icon while the button is open, in place of `icon`.
- `open`: Whether it is open, when the app holds it.
- `onOpenChanged`: Asked to open or close.
- `direction`: Where the actions are: above the button, or beside it.
- `tint`: The button's colour; the page's accent when null.
- `color`: The colour of the `icon`; white when null, as on a `GlassButton` with a tint.
- `kind`: Regular or clear glass.

API: [GlassFab](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassFab-class.html)

## Shared behaviour

- **Keyboard and focus.** It is a Tab stop, and keeps the focus after a press.
- **Screen readers.** Give one that only shows an icon a name, such as "Add note".
- **Direction and type.** It stands at the lower right, and in right-to-left text at the lower left. Leave room at the end of the page, so that it covers no row.
