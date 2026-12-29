# Count badge in Pixel

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/pixel_art.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md) for a figure that matters by itself.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read messages

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        const Text('Inbox'),
        const PixelGapY(6),
        PixelBadge(label: '$unread', semanticLabel: '$unread unread'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `label`: The figure or word; none for a pip.
- `child`: What the badge sits on the corner of.
- `tone`: What it says: danger for a count that wants attention, or fill, neutral, success, warning, info.
- `semanticLabel`: What a screen reader hears; the label when null.
- `style`: Overrides, over PixelThemeData.badgeStyle: backgroundColor the tab, foregroundColor the figure.

API: [PixelBadge](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** A badge takes no focus. The control it stands on does.
- **Screen readers.** Where a number alone says too little, give the badge words, such as "3 unread".
- **Direction and type.** The badge stands at the end of its control, so it changes sides in right-to-left text.
