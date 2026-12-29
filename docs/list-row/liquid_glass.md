# List row in Liquid Glass

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/liquid_glass.md) for an item with more content and actions of its own.
- [Grouped list](https://wenkaifan0720.github.io/flutter_design_systems/docs/grouped-list/liquid_glass.md) for rows that belong under one name.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/liquid_glass.md) for comparing several facts of each item.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read a message

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});

  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 110,
      child: GlassList(
        children: [
          GlassListSection(
            children: [
              GlassListRow(
                title: const Text('Route change'),
                subtitle: Text(read ? 'Read' : 'Unread'),
                accessory: GlassRowAccessory.chevron,
                onTap: () => setState(() => read = !read),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadMessage()),
  ),
);
```

## Parameters

- `title`: What the row is.
- `subtitle`: More about it, under the title in smaller grey words.
- `leading`: A picture before the words, centred in a column of its own: 30 points wide, say.
- `additionalInfo`: More about it at the end in grey, such as a setting's value (under the title at the accessibility text sizes), as CupertinoListTile's additionalInfo.
- `badge`: A count or a short word at the end in grey, as SwiftUI's `.badge` on a list row: unlike `additionalInfo` it stays on the title's line at every text size.
- `trailing`: A control at the end, before the `accessory`.
- `accessory`: A chevron or a checkmark at the end.
- `role`: The colour of the title: the ink, the accent colour for an action, red for one that removes.
- `onTap`: Called when the row is tapped; the row is a button when it is set.
- `enabled`: Whether it can be used: at half its strength when not, as Apple's.
- `semanticLabel`: What a screen reader says for it, in place of its words.

API: [GlassListRow](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassListRow-class.html)

## Shared behaviour

- **Keyboard and focus.** The row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Direction and type.** What stands at the start and at the end changes sides in right-to-left text. The row grows with larger text.
