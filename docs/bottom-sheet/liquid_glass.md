# Bottom sheet in Liquid Glass

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/liquid_glass.md) for details beside the page on a wide window.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/liquid_glass.md) for a few commands on one item.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) for a question that has to be answered.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read a delivery note

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadDeliveryNote extends StatefulWidget {
  const ReadDeliveryNote({super.key});

  @override
  State<ReadDeliveryNote> createState() => _ReadDeliveryNoteState();
}

class _ReadDeliveryNoteState extends State<ReadDeliveryNote> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassSheet(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Delivery note',
    content: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Delivery note',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Text('Leave the parcel at the side door.'),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GlassButton(
              onPressed: () => setState(() => open = false),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    ),
    child: Center(
      child: GlassButton(
        onPressed: () => setState(() => open = true),
        child: const Text('Delivery note'),
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadDeliveryNote()),
  ),
);
```

## Parameters

- `open`: Whether it is there.
- `onOpenChanged`: Asks to close it, after a tap beside it, when a finger has pulled it away, after Escape or the system's back.
- `content`: The content of the sheet.
- `child`: What is there before.
- `heights`: The heights the sheet can stop at: up to 1 as a fraction of the room on the screen, and from 40 in points.
- `grabber`: Whether a grabber shows at its top: a button that takes it to its next height, from the highest back to the lowest, and closes one of a single height.
- `grouped`: Whether the content is a grouped list of `GlassListSection`s, as in a form.
- `cardSize`: The room it has in the middle of a screen that is wider.
- `semanticLabel`: The name for a screen reader.

API: [GlassSheet](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Escape, a tap outside or a drag down closes it. With the focus on its handle, Up and Down make the sheet taller or lower.
- **Screen readers.** Give the sheet a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** Give it content that can scroll, for text at 200% and for the keyboard on the screen. In a wide window some design systems show the same content in a dialog.
