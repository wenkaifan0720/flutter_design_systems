# Floating action button: `GlassFab`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`GlassButton`](button.md) for every other action.
- [`GlassNavigationBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`GlassFab(…)`

- `required Widget icon`: The icon on the button.
- `required String semanticLabel`: What a screen reader says for the button.
- `required List<GlassFabAction> actions`: The actions it opens, the nearest first.
- `Widget? openIcon`: The icon while the button is open, in place of `icon`.
- `bool? open`: Whether it is open, when the app holds it.
- `ValueChanged<bool>? onOpenChanged`: Asked to open or close.
- `AxisDirection direction = AxisDirection.up`: Where the actions are: above the button, or beside it.
- `double? diameter`: How large the button is: 56 when null, and 36 with a Mac's sizes (`GlassSizes`).
- `double? actionDiameter`: How large its actions are.
- `double? spacing`: How far apart the button and its actions are: when null 12 at the button's usual size, and more or less as `diameter` makes it larger or smaller.
- `Color? tint`: The button's colour; the page's accent when null.
- `Color? color`: The colour of the `icon`; white when null, as on a `GlassButton` with a tint.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassFabAction(…)`: One action of a `GlassFab`.

- `required Widget icon`: What lies on its drop.
- `required String label`: What a screen reader says for it.
- `required VoidCallback onPressed`: What it does; the actions go back into the button after it.

`GlassKind`: `regular`, `clear`, `sheet`

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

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
```
