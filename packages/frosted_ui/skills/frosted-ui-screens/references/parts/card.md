# Card: `FrostedCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`FrostedListTile`](list-row.md) for many items of the same kind.
- [`FrostedListSection`](grouped-list.md) for settings and other rows that belong together.
- [`FrostedStat`](stat-tile.md) for a single figure.

## How it is made

`FrostedCard(…)`

- `required Widget child`: Supplies the contents of the component.
- `EdgeInsetsGeometry? padding`: Sets the space inside the component.
- `VoidCallback? onPressed`: Runs when the reader activates the component.
- `String? semanticLabel`: The label exposed to a screen reader.
- `FocusNode? focusNode`
- `bool autofocus = false`

`FrostedCard.rim(…)`: The spectrum rim, 1 along the top, in place of the light.

`FrostedCard.record(…)`: The rim over a tint of `hue` from the top start corner: a record's or a category's head tile. Also takes `FrostedHue? hue`.

`FrostedCard.hero(…)`: The rim over a tint of `hue` from the top centre, the content centred. Also takes `FrostedHue? hue`.

`FrostedCard.ghost(…)`: The faint white of something not yet real.

## Its pieces

`FrostedHue(…)`

- `required Color a`: The first stop of the hue's marks.
- `required Color b`: The second stop of the hue's marks.
- `required Color foreground`: The hue's text colour for words and figures on its tint.
- `required Color foregroundDeep`: The deeper text colour for labels set on the marks themselves.
- `required Color tint`: The hue's fill.
- `required Color tintSolid`: The hue's small solid: a monogram, a token, a legend dot.
- `required Color edge`: The hue's hairline.
- `Color? foregroundQuiet`: A share's figures on the hue's pane, quieter than `foreground`.
- `Color? foregroundNote`: A note or a due day on the hue's pane.

`FrostedHue.turned(…)`: A hue of the spectrum turned to `degrees` on the wheel, at Frosted's pastel lightness, for a record that names no spectrum: its marks at 74% and 72% lightness fifteen degrees apart, its text colour at 36% (80% when `dark`), its deep text colour (on the marks themselves, a share's plate) at 24%. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

Used with it: [`FrostedButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            FrostedButton(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}
```
