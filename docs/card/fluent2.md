# Card in Fluent

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md) for many items of the same kind.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/fluent2.md) for settings and other rows that belong together.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md) for a single figure.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Pin a note

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Fluent2Card(
        children: [
          const Fluent2CardHeader(
            header: Text('Route note'),
            description: Text('Meet at the west entrance.'),
          ),
          Fluent2Button(
            onPressed: () => setState(() => pinned = !pinned),
            child: Text(pinned ? 'Unpin' : 'Pin'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: PinNote()),
  ),
);
```

## Parameters

- `children`: The content, such as `Fluent2CardPreview`, `Fluent2CardHeader`, text and `Fluent2CardFooter`.
- `appearance`: How it stands out from the page.
- `size`: The space around and between the children.
- `orientation`: Whether the children are in a column or a row.
- `onPressed`: Called when the card is pressed; null makes it a plain surface.
- `selected`: Whether it is selected; null when it can't be selected.
- `onSelected`: Called with the new value of `selected`; null disables a card that has one.
- `semanticLabel`: The name for a screen reader; when null, the text inside.
- `style`: Its style, over `Fluent2ThemeData.cardTheme`.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [Fluent2Card](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Card-class.html)

## Shared behaviour

- **Keyboard and focus.** A card that is a button is one Tab stop. In any other card only the controls in it are.
- **Screen readers.** A card that is a button is read as one, with all its words. Keep other controls out of it, or they are hard to find.
- **Direction and type.** The content follows the reading direction, and the card grows with larger text.
