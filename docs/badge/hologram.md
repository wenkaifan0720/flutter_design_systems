# Count badge in Hologram

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hologram.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hologram.md) for a figure that matters by itself.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read messages

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});

  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) {
    // The glyph grows with the reader's text, as the count on it does.
    final inbox = Icon(
      LucideIcons.inbox,
      size: MediaQuery.textScalerOf(context).scale(24),
      semanticLabel: unread == 0 ? 'Inbox, no unread messages' : 'Inbox',
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // No count, no badge: a dot would still say something is unread.
          if (unread == 0)
            inbox
          else
            HologramBadge(
              label: '$unread',
              semanticLabel: '$unread unread',
              child: inbox,
            ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () =>
                setState(() => unread = unread == 0 ? 3 : unread - 1),
            child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `label`: Its words or count; null for a dot.
- `child`: What it is pinned to, at its top end corner.
- `tone`: Its light; null for the palette's own.
- `icon`: A glyph before the words.
- `semanticLabel`: What a screen reader hears; the label when null.
- `style`: Overrides, over `HologramThemeData.badgeStyle`.

API: [HologramBadge](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
