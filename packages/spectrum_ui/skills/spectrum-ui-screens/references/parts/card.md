# Card: `SpectrumCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`SpectrumListTile`](list-row.md) for many items of the same kind.
- [`SpectrumList`](grouped-list.md) for settings and other rows that belong together.
- [`SpectrumStat`](stat-tile.md) for a single figure.

## How it is made

`SpectrumCard(…)`

- `Widget? preview`: A picture at the top, as wide as the card.
- `double? previewAspectRatio = 3 / 2`: The width of `preview` divided by its height; when null, the picture has its own height.
- `Widget? title`: The title.
- `Widget? description`: A short text below the title.
- `Widget? menu`: A button after the title, usually for a menu.
- `Widget? footer`: Something at the bottom, such as a date or a button.
- `Widget? child`: Other content, below the description.
- `SpectrumSize size = SpectrumSize.m`: The size, which sets the width and the text styles.
- `SpectrumCardDensity density = SpectrumCardDensity.regular`: The space around the text.
- `SpectrumCardVariant variant = SpectrumCardVariant.primary`: The background.
- `VoidCallback? onPressed`: Called when pressed; null when the card can't be opened.
- `bool isSelected = false`: Whether it is selected.
- `ValueChanged<bool>? onSelectedChanged`: Called with the new value when its checkbox is pressed, or the card when it has no `onPressed`.
- `String? semanticLabel`: The name for a screen reader; the texts of the card when null.
- `FocusNode? focusNode`: The focus node of a card that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`SpectrumCardDensity`: `compact`, `regular`, `spacious`

`SpectrumCardVariant`: `primary`, `secondary`, `tertiary`, `quiet`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md), [`SpectrumButtonVariant`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      child: SpectrumCard(
        title: const Text('Route note'),
        description: const Text('Meet at the west entrance.'),
        footer: SpectrumButton(
          variant: SpectrumButtonVariant.secondary,
          onPressed: () => setState(() => pinned = !pinned),
          child: Text(pinned ? 'Unpin' : 'Pin'),
        ),
      ),
    ),
  );
}
```
