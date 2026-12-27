# Count badge in IBM Carbon

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/carbon.md) for a word.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/carbon.md) for a figure that matters by itself.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read messages

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        const SizedBox(height: 12),
        CarbonBadge(count: unread),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `count`: The count.
- `child`: What it marks; null: the badge alone.
- `maxCount`: The most it writes before "+".
- `semanticLabel`: What a screen reader hears; null: the figure.
- `style`: Overrides, over `CarbonThemeData.badgeStyle`: its background (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (square unless `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners` give another), `RawStyle.shadows`, the figure's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the padding round it and its size (at least 20 by 20 of its own).

API: [CarbonBadge](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Mark one read and activate it repeatedly. Reset inbox restores the three messages.
- **Screen readers.** Read the inbox name, then its unread count. Look-specific badges can hide the mark at zero.
- **Direction and type.** The count stays with the inbox in RTL. Check the badge and its action at both text sizes.
