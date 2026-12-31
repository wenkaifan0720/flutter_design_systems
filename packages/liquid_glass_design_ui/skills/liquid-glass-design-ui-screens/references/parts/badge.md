# Count badge: `GlassBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`GlassTag`](tag.md) for a word.
- [`GlassStat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`GlassBadge(…)`

- `int? count`: The number shown; none at 0.
- `String? label`: A short word shown in place of a count.
- `String? semanticLabel`: What a screen reader hears of it, in the app's words, such as "3 unread"; when null the count or `label` itself, and nothing for a dot.
- `GlassBadgePlace place = GlassBadgePlace.button`: Where it is on `child`.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `required Widget child`: What it marks.

`GlassBadge.dot(…)`: Marks `child` with a red dot and no words, as large as a one-figure count and where one stands. Without `count`, `label`.

## Its pieces

`GlassBadgePlace`: `button`, `icon`

Used with it: [`GlassButton`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});

  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassBadge(
          count: unread,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(CupertinoIcons.tray, size: 28, semanticLabel: 'Inbox'),
          ),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```
